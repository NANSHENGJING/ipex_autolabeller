import 'dart:typed_data';
import 'package:flutter_libserialport/flutter_libserialport.dart';
import 'ls_cnet_protocol.dart';
import 'cnet_utils.dart';
import 'dart:async'; // Future, Timer

class LsPlcSerialService {
  // 싱글톤 인스턴스
  static final LsPlcSerialService _instance = LsPlcSerialService._internal();

  // 팩토리 생성자
  factory LsPlcSerialService() {
    return _instance;
  }

  // 내부 생성자
  LsPlcSerialService._internal();

  SerialPort? _port;
  String portName = '';
  int baudRate = 19200;

  /// 초기 설정
  void init({required String portName, int baudRate = 19200}) {
    this.portName = portName;
    this.baudRate = baudRate;
  }

  /// 1. 포트 열기 및 설정
  bool open() {
    try {
      _port = SerialPort(portName);
      if (!_port!.openReadWrite()) {
        print('❌ 포트 열기 실패: $portName');
        return false;
      }

      final config = SerialPortConfig();
      config.baudRate = baudRate;
      config.bits = 8;
      config.stopBits = 1;
      config.parity = SerialPortParity.none;
      _port!.config = config;

      print('✅ 포트($portName) 연결 성공!');
      return true;
    } catch (e) {
      print('❌ 설정 오류: $e');
      return false;
    }
  }

  /// 2. 연결 종료
  void close() {
    _port?.close();
    _port = null;
  }

  /// 연결 상태 확인
  bool get isOpen => _port?.isOpen ?? false;

  /// 5. Raw Command 전송 (테스트용)
  /// [body]: "00rSS0106%MW100" 형태의 문자열
  /// Return: 수신된 전체 Raw String (ACK...ETXBCC) 또는 null
  Future<String?> sendRawPacket(String body) async {
    if (_port == null || !_port!.isOpen) return null;

    try {
      // 1. 패킷 생성
      List<int> request = LsCnetProtocol.buildRawRequest(body);

      // 2. 버퍼 비우기
      if (_port!.bytesAvailable > 0) {
        _port!.read(_port!.bytesAvailable);
      }

      // 3. 전송
      _port!.write(Uint8List.fromList(request));
      // ignore: avoid_print
      print(
        '📤 Raw 전송: ${request.map((e) => e.toRadixString(16).padLeft(2, '0')).join(' ')}',
      );

      // 4. 응답 대기
      List<int> buffer = [];
      Stopwatch stopwatch = Stopwatch()..start();
      const int timeoutMs = 2000;

      while (stopwatch.elapsedMilliseconds < timeoutMs) {
        if (_port!.bytesAvailable > 0) {
          buffer.addAll(_port!.read(_port!.bytesAvailable));
          if (buffer.contains(CnetUtils.ETX) ||
              buffer.contains(CnetUtils.EOT)) {
            break;
          }
        }
        await Future.delayed(Duration(milliseconds: 10));
      }
      stopwatch.stop();

      // ignore: avoid_print
      print('📥 Raw 수신: ${String.fromCharCodes(buffer)}');
      if (buffer.isEmpty) return null;

      return String.fromCharCodes(buffer);
    } catch (e) {
      // ignore: avoid_print
      print('❌ Raw 통신 오류: $e');
      return null;
    }
  }
}
