// ignore_for_file: avoid_print, constant_identifier_names
import 'dart:async';
import 'dart:collection';
import 'dart:typed_data';
import 'package:flutter_libserialport/flutter_libserialport.dart';
import 'serial_config.dart';
import 'crc_utils.dart';

/// A wrapper around [SerialPort] to handle communication logic.
class SerialDevice {
  final SerialConfig config;
  SerialPort? _serialPort;
  SerialPortReader? _reader;

  /// Stream controller for received data.
  final _receivedDataController = StreamController<Uint8List>.broadcast();

  /// Returns a stream of received data.
  Stream<Uint8List> get receivedDataStream => _receivedDataController.stream;

  bool get isOpen => _serialPort?.isOpen ?? false;

  /// Generic map to store UI-related state (e.g. last read values)
  final Map<String, dynamic> uiState = {};

  /// Callback for debug logging (e.g. Tx/Rx hex strings)
  Function(String message)? onDebugLog;

  // --- Queue & Buffer Management ---
  final Queue<Future<void> Function()> _commandQueue = ListQueue();
  bool _isProcessingQueue = false;
  final List<int> _rxBuffer = [];
  final StreamController<void> _rxNotifier = StreamController<void>.broadcast();

  SerialDevice(this.config);

  /// Enqueues a command to ensure sequential execution (Mutex behavior).
  Future<T> _enqueueCommand<T>(Future<T> Function() command) {
    final completer = Completer<T>();

    _commandQueue.add(() async {
      if (!isOpen) {
        if (!completer.isCompleted) {
          completer.completeError(Exception('Serial port is not open.'));
        }
        return;
      }
      try {
        final result = await command();
        if (!completer.isCompleted) {
          completer.complete(result);
        }
      } catch (e) {
        if (!completer.isCompleted) {
          completer.completeError(e);
        }
      }
    });

    _processQueue();

    return completer.future;
  }

  /// Processes the command queue items sequentially to prevent Promise/Future infinite-chaining memory leaks.
  Future<void> _processQueue() async {
    if (_isProcessingQueue) return;
    _isProcessingQueue = true;

    try {
      while (_commandQueue.isNotEmpty) {
        final command = _commandQueue.removeFirst();
        await command();
      }
    } finally {
      _isProcessingQueue = false;
    }
  }

  /// Executes a request, clears the buffer, writes TX data, and waits for a specific parsed response.
  Future<T> _executeCommand<T>(
    Uint8List? txData,
    T? Function(List<int> buffer) parser,
    int timeoutMs,
  ) async {
    _rxBuffer.clear(); // Clear garbage from previous commands

    final completer = Completer<T>();
    final subscription = _rxNotifier.stream.listen((_) {
      if (completer.isCompleted) return;
      try {
        final result = parser(_rxBuffer);
        if (result != null) {
          completer.complete(result);
        }
      } catch (e) {
        if (!completer.isCompleted) {
          completer.completeError(e);
        }
      }
    });

    try {
      if (txData != null) {
        await write(txData); // Write to port
      }
      final result = await completer.future.timeout(
        Duration(milliseconds: timeoutMs),
        onTimeout: () => throw TimeoutException('Command timed out'),
      );
      return result;
    } finally {
      await subscription.cancel();
    }
  }

  void _log(String prefix, List<int> data) {
    if (onDebugLog == null) return;
    final hex = data
        .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
        .join(' ');
    onDebugLog!('$prefix: $hex');
  }

  /// Opens the serial port with the configured settings.
  Future<void> open() async {
    if (isOpen) return;

    try {
      final port = SerialPort(config.portName);
      if (!port.openReadWrite()) {
        throw Exception(
          'Failed to open port ${config.portName}. Error: ${SerialPort.lastError}',
        );
      }

      final serialConfig = port.config;
      serialConfig.baudRate = config.baudRate;
      serialConfig.bits = config.dataBits;
      serialConfig.stopBits = config.stopBits;
      serialConfig.parity = config.parity;
      port.config = serialConfig;

      _serialPort = port;

      _reader = SerialPortReader(port, timeout: config.readTimeout);
      _reader!.stream.listen(
        (data) {
          _log('Rx', data);
          _rxBuffer.addAll(data);

          // Prevent memory leak if buffer isn't cleared by executing commands.
          if (_rxBuffer.length > 4096) {
            print('Serial Rx Buffer exceeded 4096 bytes. Clearing noise.');
            _rxBuffer.clear();
          }

          _rxNotifier.add(null);
          _receivedDataController.add(data);
        },
        onError: (error) {
          print('Serial Read Error: $error');
        },
        onDone: () {
          print('Serial Read Stream Done');
          close();
        },
      );

      print('Serial port ${config.portName} opened successfully.');
    } catch (e) {
      print('Error opening serial port: $e');
      await close();
      rethrow;
    }
  }

  /// Closes the serial port and releases resources reliably.
  Future<void> close() async {
    try {
      _reader?.close();
    } catch (e) {
      print('Error closing reader: $e');
    } finally {
      _reader = null;
    }

    try {
      if (_serialPort != null) {
        if (_serialPort!.isOpen) {
          _serialPort!.close();
        }
        _serialPort!.dispose();
      }
    } catch (e) {
      print('Error closing port: $e');
    } finally {
      _serialPort = null;
    }

    print('Serial port ${config.portName} closed/disposed.');
  }

  /// Writes data to the serial port.
  Future<void> write(Uint8List data) async {
    if (!isOpen) {
      throw Exception('Serial port is not open.');
    }

    try {
      _log('Tx', data);
      final bytesWritten = _serialPort!.write(
        data,
        timeout: config.writeTimeout,
      );
      if (bytesWritten != data.length) {
        print('Warning: Wrote $bytesWritten bytes, expected ${data.length}');
      }
    } catch (e) {
      print('Error writing to serial port: $e');
      rethrow;
    }
  }

  /// Sends a command and waits for a response.
  Future<Uint8List> sendCommand(
    Uint8List command, {
    int? timeout,
    int? retries,
  }) async {
    return _enqueueCommand(() async {
      final effectiveTimeout = timeout ?? config.readTimeout;
      final effectiveRetries = retries ?? config.retryCount;
      int attempt = 0;

      while (attempt <= effectiveRetries) {
        try {
          return await _executeCommand<Uint8List>(command, (buffer) {
            if (buffer.isNotEmpty) {
              return Uint8List.fromList(buffer); // Complete on first chunk
            }
            return null;
          }, effectiveTimeout);
        } catch (e) {
          attempt++;
          if (attempt > effectiveRetries) {
            rethrow;
          }
          print('Retry $attempt/$effectiveRetries for command due to: $e');
          await Future.delayed(Duration(milliseconds: config.retryDelay));
        }
      }
      throw TimeoutException('Failed after retries');
    });
  }

  /// Parses the battery level from a specific packet format.
  Future<int> getBatteryLevel({int timeout = 100}) async {
    return _enqueueCommand(() async {
      return await _executeCommand<int>(
        null, // No TX data for broadcast messages
        (buffer) {
          final stxIndex = buffer.indexOf(0x02); // STX = 0x02
          if (stxIndex != -1 && buffer.length >= stxIndex + 12) {
            if (buffer[stxIndex + 7] == 0x42) {
              final levelBytes = buffer.sublist(stxIndex + 8, stxIndex + 11);
              final levelStr = String.fromCharCodes(levelBytes);
              final level = int.tryParse(levelStr);
              if (level != null) return level;
            }
          }
          return null;
        },
        timeout,
      );
    });
  }

  /// Gets the weight from the connected scale.
  Future<double> getWeight(
    ScaleType type, {
    int slaveId = 1,
    int timeout = 100,
  }) async {
    return _enqueueCommand(() async {
      Uint8List requestPacket;
      if (type == ScaleType.ACOM) {
        requestPacket = Uint8List.fromList([0x11]);
      } else {
        final idString = slaveId.toString().padLeft(2, '0');
        requestPacket = Uint8List.fromList([
          0x02,
          ...idString.codeUnits,
          0x52, // 'R'
          0x43, // 'C'
          0x57, // 'W'
          0x54, // 'T'
          0x03, // ETX
        ]);
      }

      return await _executeCommand<double>(requestPacket, (buffer) {
        if (type == ScaleType.ACOM) {
          final sohIndex = buffer.indexOf(0x01);
          if (sohIndex != -1) {
            final eotIndex = buffer.indexOf(0x04, sohIndex);
            if (eotIndex != -1 && eotIndex > sohIndex + 8) {
              try {
                final signByte = buffer[sohIndex + 3];
                final weightBytes = buffer.sublist(sohIndex + 4, sohIndex + 10);
                String weightStr = String.fromCharCodes(weightBytes).trim();
                double? weight = double.tryParse(weightStr);
                if (weight != null) {
                  return signByte == 0x2D ? -weight : weight;
                }
              } catch (_) {}
            }
          }
        } else {
          final stxIndex = buffer.indexOf(0x02);
          if (stxIndex != -1 && buffer.length >= stxIndex + 22) {
            if (buffer[stxIndex + 21] == 0x03) {
              try {
                final signByte = buffer[stxIndex + 11];
                final weightBytes = buffer.sublist(
                  stxIndex + 12,
                  stxIndex + 19,
                );
                String weightStr = String.fromCharCodes(weightBytes).trim();
                double? weight = double.tryParse(weightStr);
                if (weight != null) {
                  return signByte == 0x2D ? -weight : weight;
                }
              } catch (_) {}
            }
          }
        }
        return null;
      }, timeout);
    });
  }

  /// Gets the voltage level percentage.
  Future<int> getVoltageLevel(
    double minVoltage,
    double maxVoltage, {
    int timeout = 100,
  }) async {
    return _enqueueCommand(() async {
      final requestPacket = Uint8List.fromList([
        0x01,
        0x04,
        0x00,
        0x00,
        0x00,
        0x01,
        0x31,
        0xCA,
      ]);

      return await _executeCommand<int>(requestPacket, (buffer) {
        if (buffer.length >= 7) {
          if (buffer[0] == 0x01 && buffer[1] == 0x04 && buffer[2] == 0x02) {
            try {
              final hi = buffer[3];
              final lo = buffer[4];

              final rawValue = (hi << 8) | lo;
              final voltage = rawValue / 100.0;

              double percentage =
                  ((voltage - minVoltage) / (maxVoltage - minVoltage)) * 100;
              if (percentage < 0) percentage = 0;
              if (percentage > 100) percentage = 100;

              return percentage.toInt();
            } catch (_) {}
          }
        }
        return null;
      }, timeout);
    });
  }

  /// Sets the Sign M Value.
  Future<void> setSgnMValue(
    String pID,
    String value, {
    int timeout = 100,
  }) async {
    return _enqueueCommand(() async {
      final int? id = int.tryParse(pID);
      if (id == null) {
        throw Exception('Invalid pID: $pID');
      }

      final List<int> txBuffer = [];
      final codeUnits = value.codeUnits;

      for (int i = 0; i < codeUnits.length; i++) {
        txBuffer.add((id + 224) & 0xFF);
        txBuffer.add((i + 1) & 0xFF);
        txBuffer.add(codeUnits[i] & 0xFF);
      }

      await write(Uint8List.fromList(txBuffer));
    });
  }

  /// Sets the Sign M Dot Position.
  Future<void> setSgnMDot(
    String pID,
    String position, {
    int timeout = 100,
  }) async {
    return _enqueueCommand(() async {
      final int? id = int.tryParse(pID);
      final int? pos = int.tryParse(position);

      if (id == null || pos == null) {
        throw Exception('Invalid pID or position');
      }

      final List<int> txBuffer = [(id + 224) & 0xFF, (pos + 208) & 0xFF];
      await write(Uint8List.fromList(txBuffer));
    });
  }

  /// Sets the Sign M Flash Position.
  Future<void> setSgnMFlash(
    String pID,
    String position, {
    int timeout = 100,
  }) async {
    return _enqueueCommand(() async {
      final int? id = int.tryParse(pID);
      final int? pos = int.tryParse(position);

      if (id == null || pos == null) {
        throw Exception('Invalid pID or position');
      }

      final List<int> txBuffer = [(id + 224) & 0xFF, (pos + 240) & 0xFF];
      await write(Uint8List.fromList(txBuffer));
    });
  }

  /// Reads generic sensor data from Curtain controller (Modbus).
  Future<List<bool>> getCurtainSensor(
    int funcCode,
    int startAddr,
    int count, {
    int slaveId = 1,
    int timeout = 100,
  }) async {
    return _enqueueCommand(() async {
      final List<int> request = [
        slaveId & 0xFF,
        funcCode & 0xFF,
        (startAddr >> 8) & 0xFF,
        startAddr & 0xFF,
        (count >> 8) & 0xFF,
        count & 0xFF,
      ];

      int crc = CrcUtils.getCrc16Modbus(request);
      request.add(crc & 0xFF); // Lo
      request.add((crc >> 8) & 0xFF); // Hi

      return await _executeCommand<List<bool>>(Uint8List.fromList(request), (
        buffer,
      ) {
        if (buffer.isNotEmpty && buffer[0] == slaveId) {
          int expectedLenSuccess = (count * 2) + 5;

          if (buffer.length >= 5) {
            if (buffer.length == 5 && buffer[1] != funcCode) {
              if (CrcUtils.compareCrc16Modbus(buffer, 5)) {
                throw Exception('Modbus Exception: Code ${buffer[2]}');
              }
            }

            if (buffer.length >= expectedLenSuccess) {
              if (buffer[1] == funcCode && buffer[2] == (count * 2)) {
                if (CrcUtils.compareCrc16Modbus(buffer, expectedLenSuccess)) {
                  final List<bool> results = [];
                  final int byteCount = count * 2;

                  for (int i = 0; i < byteCount; i++) {
                    int byte = buffer[3 + i];
                    for (int bit = 0; bit < 8; bit++) {
                      results.add(((byte >> bit) & 1) == 1);
                    }
                  }

                  return results;
                }
              }
            }
          }
        }
        return null;
      }, timeout);
    });
  }

  /// Disposes the controller.
  void dispose() {
    close();
    _receivedDataController.close();
    _rxNotifier.close();
  }
}

enum ScaleType { CAS, ACOM }
