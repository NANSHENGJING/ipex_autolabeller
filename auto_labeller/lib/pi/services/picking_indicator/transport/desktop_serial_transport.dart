import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_libserialport/flutter_libserialport.dart';
import 'picking_indicator_transport.dart';
// import '../../../../util/logger.dart';

/// Windows/Linux/MacOS용 Serial Transport 구현체
class DesktopSerialTransport implements PickingIndicatorTransport {
  final String _portName;
  SerialPort? _serialPort;
  SerialPortReader? _reader;
  final StreamController<Uint8List> _streamController =
      StreamController<Uint8List>.broadcast();

  DesktopSerialTransport(this._portName);

  @override
  String get portName => _portName;

  @override
  bool get isConnected => _serialPort != null && _serialPort!.isOpen;

  @override
  Stream<Uint8List> get dataStream => _streamController.stream;

  @override
  Future<void> connect() async {
    if (isConnected) return;

    try {
      _serialPort = SerialPort(_portName);

      if (!_serialPort!.openReadWrite()) {
        throw Exception("Failed to open port $_portName");
      }

      // 포트 설정
      final config = SerialPortConfig();
      config.baudRate = 115200;
      config.bits = 8;
      config.parity = SerialPortParity.none;
      config.stopBits = 1;
      config.xonXoff = 0;
      config.rts = 1;
      config.cts = 0;
      config.dsr = 0;
      config.dtr = 1;

      _serialPort!.config = config;
      config.dispose(); // Config 객체 해제

      // Reader 시작
      _reader = SerialPortReader(_serialPort!);
      _reader!.stream.listen(
        (data) {
          _streamController.add(data);
        },
        onError: (err) {
          // AppLogger.d("Serial Reader Error: $err");
        },
      );

      // AppLogger.d("Connected to $_portName (Desktop)");
    } catch (e) {
      // AppLogger.d("Connection Failed: $e");
      _serialPort?.dispose(); // 에러 시 자원 해제 시도
      _serialPort = null;
      rethrow;
    }
  }

  @override
  Future<void> disconnect() async {
    if (_reader != null) {
      _reader!.close();
      _reader = null;
    }

    // 네이티브 Reader 스레드가 완전히 종료될 대기 시간
    await Future.delayed(const Duration(milliseconds: 500));

    if (_serialPort != null) {
      if (_serialPort!.isOpen) {
        try {
          _serialPort!.close();
        } catch (_) {}
      }

      await Future.delayed(const Duration(milliseconds: 100));
      try {
        _serialPort!.dispose();
      } catch (_) {}
      _serialPort = null;
    }
  }

  @override
  Future<void> write(Uint8List data) async {
    if (!isConnected || _serialPort == null) {
      throw Exception("Not connected");
    }

    int written = _serialPort!.write(data);
    if (written <= 0) {
      // 쓰기 실패?
      // AppLogger.d("Write returned $written");
    }
  }

  @override
  void dispose() {
    disconnect();
    _streamController.close();
  }
}
