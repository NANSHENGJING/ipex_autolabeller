import 'dart:async';
import 'dart:typed_data';
import '../../models/picking_indicator_model.dart';
import 'protocol/picking_indicator_protocol.dart';
import 'transport/picking_indicator_transport.dart';
// import '../../../util/logger.dart'; // 기존 Logger 활용

/// PI 서비스 클래스 (프로토콜 + 전송 계층 조율, 재시도/타임아웃 처리)
class PickingIndicatorService {
  final PickingIndicatorTransport _transport;
  final PickingIndicatorProtocol _protocol = PickingIndicatorProtocol();

  // 설정값
  final int retryCount;
  final int timeoutMillis;

  // 스트림 구독 관리
  StreamSubscription<Uint8List>? _subscription;

  // 수신 데이터 버퍼
  final List<int> _rxBuffer = [];

  // 응답 대기용 Completer
  Completer<CommRslt>? _responseCompleter;

  PickingIndicatorService(
    this._transport, {
    this.retryCount = 3,
    this.timeoutMillis = 500,
  });

  /// 포트 연결 및 수신 시작
  Future<void> initialize() async {
    if (!_transport.isConnected) {
      await _transport.connect();
    }
    _startListening();
  }

  /// 자원 해제
  void dispose() {
    _stopListening();
    _transport.dispose();
  }

  void _startListening() {
    _subscription?.cancel();
    _subscription = _transport.dataStream.listen(
      (data) {
        _onDataReceived(data);
      },
      onError: (e) {
        // AppLogger.d("Transport Error: $e");
        // 에러 발생 시 진행 중인 요청이 있다면 에러 처리
        if (_responseCompleter != null && !_responseCompleter!.isCompleted) {
          _responseCompleter!.complete(
            CommRslt(
              isCommSuccess: false,
              commRecvData: [],
              commErrMessage: "Transport Error: $e",
            ),
          );
        }
      },
    );
  }

  void _stopListening() {
    _subscription?.cancel();
    _subscription = null;
  }

  /// 데이터 수신 핸들러
  void _onDataReceived(Uint8List data) {
    _rxBuffer.addAll(data);

    // 현재 대기 중인 요청이 있다면 패킷 완성 여부 확인
    if (_responseCompleter != null && !_responseCompleter!.isCompleted) {
      // 프로토콜에게 이 버퍼가 완성된 패킷인지 확인 요청
      var (isComplete, packetLen) = _protocol.checkPacketComplete(
        Uint8List.fromList(_rxBuffer),
      );

      if (isComplete) {
        // 완성된 패킷 추출
        List<int> packet = _rxBuffer.sublist(0, packetLen);

        // 버퍼에서 추출한 만큼 제거 (나머지는 다음 패킷일 수 있음)
        _rxBuffer.removeRange(0, packetLen);

        // 성공 완료
        _responseCompleter!.complete(
          CommRslt(
            isCommSuccess: true,
            commRecvData: packet,
            commErrMessage: "Success",
          ),
        );
      }
    }
  }

  /// 명령 전송 및 응답 대기 (Transaction)
  Future<PickingIndicatorStatus?> sendCommand({
    required int piId,
    required PiCommand command,
    int attribute = 0,
    String data = "",
  }) async {
    // 1. 패킷 생성
    Uint8List packet = _protocol.createPacket(
      piId: piId,
      command: command,
      attribute: attribute,
      data: data,
    );

    CommRslt? lastResult;
    int nPiId = 0;

    // 2. 재시도 루프
    for (int i = 0; i < retryCount; i++) {
      // 버퍼 및 상태 초기화
      _rxBuffer.clear();
      _responseCompleter = Completer<CommRslt>();

      try {
        if (!_transport.isConnected) {
          await _transport.connect();
        }

        // 전송
        await _transport.write(packet);
        // AppLogger.d("Sent Code ($i): $packet");

        // 응답 대기 (Timeout 적용)
        lastResult = await _responseCompleter!.future.timeout(
          Duration(milliseconds: timeoutMillis),
          onTimeout: () {
            return CommRslt(
              isCommSuccess: false,
              commRecvData: [],
              commErrMessage: "Timeout",
            );
          },
        );

        if (lastResult.commRecvData.length >= 3) {
          nPiId = _asciiListToInt(lastResult.commRecvData.sublist(1, 3));
        }

        if (lastResult.isCommSuccess && nPiId == piId) {
          try {
            PickingIndicatorStatus status = _protocol.parseResponse(
              Uint8List.fromList(lastResult.commRecvData),
              command,
            );

            // 센서 감지나 작업 완료 시 ACK 전송
            if (status.isEnd || status.isSensorDetection || status.isFull) {
              await _sendAck(piId);
            }

            return status;
          } catch (parseError) {
            // 파싱 실패 시 재시도
            continue;
          }
        } else {
          // AppLogger.d("Comm Error: ${lastResult.commErrMessage}");
          continue; // 재시도
        }
      } catch (e) {
        // AppLogger.d("Tx Error: $e");
        continue;
      }
    }

    // 모든 재시도 실패
    return null;
  }

  /// ACK 패킷 전송
  Future<void> _sendAck(int piId) async {
    try {
      Uint8List ackPacket = _protocol.createAckPacket(piId);
      await _transport.write(ackPacket);
      // AppLogger.d("ACK Sent: $ackPacket");
    } catch (e) {
      // AppLogger.d("Failed to send ACK: $e");
    }
  }

  int _asciiListToInt(List<int> asciiCodes) {
    // ASCII 코드 배열 → 문자열 → 16진수 정수 변환 (예: [48, 49] → "01" → 1)
    String numericString = String.fromCharCodes(asciiCodes);
    return int.tryParse(numericString, radix: 16) ?? 0;
  }
}
