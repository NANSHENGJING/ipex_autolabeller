import 'dart:async';

import 'package:flutter/foundation.dart';

class CommonPortService {
  // SerialPortService와 UsbPortService의 공통 기능을 추출한 기본 클래스
  // SerialPort? _port;
  // StreamSubscription<Uint8List>? _rawDataSubscription;
  final StreamController<String> _scannedDataStreamController =
      StreamController<String>.broadcast();
  // final StringBuffer _lineBuffer = StringBuffer();

  // bool _isConnected = false;
  // String _currentPortName = '';

  // // 로그 메시지 (디버깅 또는 UI 표시용)
  // final List<String> _logMessages = [];
  // final StreamController<List<String>> _logStreamController =
  //     StreamController<List<String>>.broadcast();

  // // --- Getters ---
  Stream<String> get scannedDataStream => _scannedDataStreamController.stream;
  // Stream<List<String>> get logStream => _logStreamController.stream; // 로그 스트림
  // bool get isConnected => _isConnected;
  // String get currentPortName => _currentPortName;

  Future<void> connect(String portName) async {
    // 서브클래스에서 오버라이드
    throw UnimplementedError('connect');
  }

  void processRawData(Uint8List data) {
    // 서브클래스에서 오버라이드
    throw UnimplementedError('processRawData');
  }

  Future<void> disconnect() async {
    // 서브클래스에서 오버라이드
    throw UnimplementedError('disconnect');
  }

  void addLog(String message) {}
}

CommonPortService scannerPortService1 = CommonPortService();
CommonPortService scannerPortService2 = CommonPortService();
