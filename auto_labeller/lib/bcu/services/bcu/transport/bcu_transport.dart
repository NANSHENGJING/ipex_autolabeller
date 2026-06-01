import 'dart:typed_data';

/// BCU Transport 인터페이스
abstract class BcuTransport {
  /// 포트 이름
  String get portName;

  /// 연결 여부
  bool get isConnected;

  /// 데이터 수신 스트림
  Stream<Uint8List> get dataStream;

  /// 연결
  Future<void> connect();

  /// 연결 해제
  Future<void> disconnect();

  /// 데이터 전송
  Future<void> write(Uint8List data);

  /// 리소스 해제
  void dispose();
}
