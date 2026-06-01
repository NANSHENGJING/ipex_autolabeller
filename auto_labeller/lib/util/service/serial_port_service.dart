import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:ls_plc_cnet/ls_plc_cnet.dart';
import 'package:serial_module_zin/serial_module_zin.dart';

import '../../util/service/common_port_service.dart';

class SerialPortService extends ChangeNotifier implements CommonPortService {
  SerialPortService() {
    // 초기화 시 로그 스트림에 현재 로그 전달
    _logStreamController.add(List.unmodifiable(_logMessages));
  }
  SerialPort? _port;
  StreamSubscription<Uint8List>? _rawDataSubscription;
  final StreamController<String> _scannedDataStreamController =
      StreamController<String>.broadcast();
  final StringBuffer _lineBuffer = StringBuffer();

  bool _isConnected = false;
  String _currentPortName = '';

  // 로그 메시지 (디버깅 또는 UI 표시용)
  final List<String> _logMessages = [];
  final StreamController<List<String>> _logStreamController =
      StreamController<List<String>>.broadcast();

  // --- Getters ---
  @override
  Stream<String> get scannedDataStream => _scannedDataStreamController.stream;
  Stream<List<String>> get logStream => _logStreamController.stream; // 로그 스트림
  bool get isConnected => _isConnected;
  String get currentPortName => _currentPortName;

  @override
  Future<void> connect(String portName) async {
    if (_isConnected && portName == _currentPortName) {
      addLog('정보: 이미 $portName 포트에 연결되어 있습니다.');
      return;
    }
    if (_isConnected) {
      await disconnect(); // 이전 연결이 있다면 해제
    }

    _currentPortName = portName;
    addLog('포트 $portName 에 연결 시도 중...');

    try {
      _port = SerialPort(portName);
      if (!_port!.openReadWrite()) {
        final error = SerialPort.lastError;
        final errorMessage =
            '포트 $portName 열기 실패: ${error?.message} (코드: ${error?.errorCode})';
        addLog(errorMessage);
        _scannedDataStreamController.addError(Exception(errorMessage)); // 스트림에도 에러 전파
        _port?.dispose();
        _port = null;
        _isConnected = false;
        return;
      }

      final config = SerialPortConfig();
      config.baudRate = 9600; // 스캐너 설정에 맞게 수정
      config.bits = 8;
      config.parity = SerialPortParity.none;
      config.stopBits = 1;
      // 필요시 config.setFlowControl(...) 추가
      _port!.config = config;

      // flutter_libserialport 0.5.0: SerialPortReader 사용
      final reader = SerialPortReader(_port!);
      _rawDataSubscription = reader.stream.listen(
        processRawData,
        onError: (error) {
          final errorMessage = '시리얼 스트림 오류: $error';
          addLog(errorMessage);
          _scannedDataStreamController.addError(Exception(errorMessage));
          disconnect();
        },
        onDone: () {
          addLog('시리얼 스트림 종료 (포트 닫힘 또는 연결 해제)');
          // port.close() 호출로 onDone이 트리거될 수 있으므로 중복 호출 방지
          if (_isConnected) {
            disconnect();
          }
        },
      );

      _isConnected = true;
      addLog('포트 $portName 연결됨');
    } catch (e, s) {
      final errorMessage = '포트 연결 중 예외 발생: $e';
      addLog('$errorMessage\n$s');
      _scannedDataStreamController.addError(Exception(errorMessage));
      await disconnect(); // 예외 발생 시 정리
    }
  }

  @override
  void processRawData(Uint8List data) {
    String decodedChunk;
    try {
      decodedChunk = utf8.decode(data, allowMalformed: true);
    } catch (e) {
      addLog('데이터 디코딩 오류: $e. Raw: $data');
      return;
    }

    _lineBuffer.write(decodedChunk);
    String bufferContent = _lineBuffer.toString();
    int newlineIndex;
    // ETX(0x03) 기준으로 라인 분리
    while ((newlineIndex = bufferContent.indexOf(utf8.decode([0x03]))) != -1) {
      final line = bufferContent.substring(0, newlineIndex + 1).trim();
      if (line.isNotEmpty) {
        _scannedDataStreamController.add(line);
        addLog('스캔 데이터: $line');
      }
      bufferContent = bufferContent.substring(newlineIndex + 1);
    }
    _lineBuffer.clear();
    _lineBuffer.write(bufferContent); // 남은 부분 저장
  }

  @override
  Future<void> disconnect() async {
    if (!_isConnected && _port == null) {
      // addLog('정보: 이미 연결 해제되어 있습니다.'); // 너무 자주 로깅될 수 있음
      return;
    }
    addLog('포트 $_currentPortName 연결 해제 중...');

    await _rawDataSubscription?.cancel();
    _rawDataSubscription = null;

    // 포트가 닫히면 SerialPortReader 스트림도 자동 종료됨
    try {
      _port?.close();
    } catch (e) {
      addLog('포트 닫기 오류: $e');
    }
    _port?.dispose();
    _port = null;

    _isConnected = false;
    _currentPortName = '';
    _lineBuffer.clear();
    addLog('포트 연결 해제됨');
  }

  @override
  void addLog(String message) {
    final timestamp = DateTime.now().toIso8601String().substring(11, 23);
    final logEntry = '$timestamp: $message';
    debugPrint('SerialService LOG: $logEntry');
    _logMessages.insert(0, logEntry);
    if (_logMessages.length > 100) {
      _logMessages.removeLast();
    }
    _logStreamController.add(List.unmodifiable(_logMessages));
  }

  @override
  void dispose() {
    super.dispose();
    addLog('SerialPortService dispose');
    disconnect().then((_) {
      _scannedDataStreamController.close();
      _logStreamController.close();
    });
  }
}

final SerialPortService serialPortService = SerialPortService();
final SerialPortService serialPortService2 = SerialPortService();
final LsPlcSerialService plcService = LsPlcSerialService();
final SerialManager serialManager = SerialManager();
