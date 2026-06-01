import 'dart:typed_data';

/// PI 통신 하드웨어 추상화 인터페이스 (USB, Serial 등 통신 방식 무관)
abstract class PickingIndicatorTransport {
  /// 포트 이름 (예: COM1, /dev/ttyUSB0)
  String get portName;

  /// 연결 여부
  bool get isConnected;

  /// 장치 연결
  Future<void> connect();

  /// 장치 연결 해제
  Future<void> disconnect();

  /// 데이터 전송
  ///
  /// [data]: 전송할 바이트 배열
  Future<void> write(Uint8List data);

  /// 장치로부터 수신되는 바이트 배열 스트림
  Stream<Uint8List> get dataStream;

  /// 자원 해제
  void dispose();
}
