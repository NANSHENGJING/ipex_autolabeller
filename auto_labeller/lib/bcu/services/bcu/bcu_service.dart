import 'dart:async';
import 'dart:typed_data';
import '../../models/bcu_model.dart';
import 'protocol/bcu_protocol.dart';
import 'transport/bcu_transport.dart';

import '../../../util/logger.dart';

/// BCU 서비스 클래스
class BcuService {
  final BcuTransport _transport;
  final BcuProtocol _protocol = BcuProtocol();

  // 응답 대기용 Completer
  Completer<BcuCommRslt>? _responseCompleter;

  // 현재 진행 중인 명령
  // int? _currentPiId;
  // BcuCommand? _currentCommand;

  BcuService(this._transport);

  /// 초기화 및 포트 연결
  Future<void> initialize() async {
    await _transport.connect();
    // 수신 데이터 스트림 리스너 등록
    _transport.dataStream.listen(
      (data) {
        _onDataReceived(data);
      },
      onError: (e) {
        // AppLogger.d("BCU Transport Error: $e");
        if (_responseCompleter != null && !_responseCompleter!.isCompleted) {
          _responseCompleter!.complete(
            BcuCommRslt(
              isCommSuccess: false,
              commRecvData: [],
              commErrMessage: "Transport Error",
              commErrException: Exception(e),
            ),
          );
        }
      },
    );
  }

  /// 연결 해제
  Future<void> dispose() async {
    await _transport.disconnect();
  }

  /// 명령 전송 (최대 maxRetries 재시도)
  Future<BcuStatus?> sendCommand({
    required int bcuId,
    required int piId,
    required BcuCommand command,
    int attribute = 0,
    String data = "",
    int maxRetries = 3,
  }) async {
    BcuCommRslt lastResult = BcuCommRslt(
      isCommSuccess: false,
      commRecvData: [],
      commErrMessage: "Init",
    );

    int nPiId = 0;

    for (int i = 0; i < maxRetries; i++) {
      try {
        // 1. 패킷 생성
        Uint8List packet = _protocol.createPacket(
          bcuId: bcuId,
          piId: piId,
          command: command,
          attribute: attribute,
          data: data,
        );

        // 2. 전송 및 응답 대기
        _responseCompleter = Completer<BcuCommRslt>();

        await _transport.write(packet);
        // AppLogger.d("Sent BCU Packet: $packet");

        lastResult = await _responseCompleter!.future.timeout(
          Duration(milliseconds: 500),
          onTimeout: () {
            return const BcuCommRslt(
              isCommSuccess: false,
              commRecvData: [],
              commErrMessage: "Timeout",
            );
          },
        );

        if (lastResult.commRecvData.length >= 6) {
          nPiId = _asciiListToInt(lastResult.commRecvData.sublist(4, 6));
        } else if (lastResult.commRecvData.length >= 5) {
          nPiId = _asciiListToInt(lastResult.commRecvData.sublist(3, 5));
        } else if (lastResult.commRecvData.length >= 3) {
          nPiId = _asciiListToInt(lastResult.commRecvData.sublist(1, 3));
        } else {
          nPiId = 0;
        }

        if (lastResult.isCommSuccess && nPiId == piId) {
          BcuStatus status = _protocol.parseResponse(
            Uint8List.fromList(lastResult.commRecvData),
          );
          // 센서 감지나 작업 완료 시 ACK 전송
          if (status.isEnd || status.isSensorDetection || status.isFull) {
            await _sendAck(bcuId, piId);
          }

          return status;
        } else {
          AppLogger.d("BCU Retry $i: $piId / ${lastResult.commErrMessage}");
          nPiId = 0;
        }
      } catch (e) {
        AppLogger.d("BCU Exception: $e");
      }
    }

    return null; // 재시도 초과
  }

  // 내부 처리

  final List<int> _rxBuffer = [];

  void _onDataReceived(Uint8List data) {
    _rxBuffer.addAll(data);

    var (isComplete, length) = _protocol.checkPacketComplete(
      Uint8List.fromList(_rxBuffer),
    );

    if (isComplete) {
      List<int> packet = _rxBuffer.sublist(0, length);
      _rxBuffer.removeRange(0, length);

      if (_responseCompleter != null && !_responseCompleter!.isCompleted) {
        _responseCompleter!.complete(
          BcuCommRslt(
            isCommSuccess: true,
            commRecvData: packet,
            commErrMessage: "",
          ),
        );
      }
    } else {
      // 패킷 미완성. 버퍼가 너무 크면 초기화
      if (_rxBuffer.length > 1024) _rxBuffer.clear();
    }
  }

  int _hex2Int(String hex) {
    int value = int.parse(hex, radix: 16);
    return value;
  }

  /// ACK 패킷 전송
  Future<void> _sendAck(int bcuId, int piId) async {
    try {
      Uint8List ackPacket = _protocol.createAckPacket(bcuId, piId);
      await _transport.write(ackPacket);
      AppLogger.d("ACK Sent: $ackPacket");
    } catch (e) {
      AppLogger.d("Failed to send ACK: $e");
    }
  }

  int _asciiListToInt(List<int> asciiCodes) {
    // ASCII 코드 배열 → 문자열 → 16진수 정수 변환 (예: [48, 49] → "01" → 1)
    String numericString = String.fromCharCodes(asciiCodes);
    return int.tryParse(numericString, radix: 16) ?? 0;
  }
}
