import 'dart:convert';
import 'cnet_utils.dart';

/// LS Cnet (XGT 전용) 프로토콜 헬퍼
class LsCnetProtocol {
  // Constants are now in CnetUtils, but for compatibility we can expose them or just use CnetUtils everywhere.
  static const int ENQ = CnetUtils.ENQ;
  static const int ACK = CnetUtils.ACK;
  static const int NAK = CnetUtils.NAK;
  static const int EOT = CnetUtils.EOT;
  static const int ETX = CnetUtils.ETX;

  /// BCC 계산 (Wrapper)
  static String calculateBCC(List<int> bytes) {
    return CnetUtils.calculateBCC(bytes);
  }

  /// Raw Command 생성
  /// [body]: ENQ 와 EOT 사이의 내용 (예: "00rSS0106%MW100")
  static List<int> buildRawRequest(String body) {
    List<int> frame = [];
    frame.add(ENQ);
    frame.addAll(utf8.encode(body));
    frame.add(EOT);

    // BCC 계산
    String bcc = CnetUtils.calculateBCC(frame);
    frame.addAll(utf8.encode(bcc));

    return frame;
  }
}
