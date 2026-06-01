import 'dart:convert';
import 'dart:typed_data';
import '../../../models/picking_indicator_model.dart';

/// Picking Indicator 통신 프로토콜 처리 클래스
///
/// 이 클래스는 하드웨어 전송 계층과 독립적으로
/// 패킷 생성, CRC 계산, 응답 데이터 파싱 등 순수 데이터 로직을 담당합니다.
class PickingIndicatorProtocol {
  static const int STX = 0x02; // Start of Text
  static const int ETX = 0x03; // End of Text
  static const int ACK = 0x06; // Acknowledge
  static const int NAK = 0x15; // Negative Acknowledge

  // CRC16-CCITT 테이블
  static const List<int> _tblCRC16 = [
    0x0000,
    0x1021,
    0x2042,
    0x3063,
    0x4084,
    0x50A5,
    0x60C6,
    0x70E7,
    0x8108,
    0x9129,
    0xA14A,
    0xB16B,
    0xC18C,
    0xD1AD,
    0xE1CE,
    0xF1EF,
    0x1231,
    0x0210,
    0x3273,
    0x2252,
    0x52B5,
    0x4294,
    0x72F7,
    0x62D6,
    0x9339,
    0x8318,
    0xB37B,
    0xA35A,
    0xD3BD,
    0xC39C,
    0xF3FF,
    0xE3DE,
    0x2462,
    0x3443,
    0x0420,
    0x1401,
    0x64E6,
    0x74C7,
    0x44A4,
    0x5485,
    0xA56A,
    0xB54B,
    0x8528,
    0x9509,
    0xE5EE,
    0xF5CF,
    0xC5AC,
    0xD58D,
    0x3653,
    0x2672,
    0x1611,
    0x0630,
    0x76D7,
    0x66F6,
    0x5695,
    0x46B4,
    0xB75B,
    0xA77A,
    0x9719,
    0x8738,
    0xF7DF,
    0xE7FE,
    0xD79D,
    0xC7BC,
    0x48C4,
    0x58E5,
    0x6886,
    0x78A7,
    0x0840,
    0x1861,
    0x2802,
    0x3823,
    0xC9CC,
    0xD9ED,
    0xE98E,
    0xF9AF,
    0x8948,
    0x9969,
    0xA90A,
    0xB92B,
    0x5AF5,
    0x4AD4,
    0x7AB7,
    0x6A96,
    0x1A71,
    0x0A50,
    0x3A33,
    0x2A12,
    0xDBFD,
    0xCBDC,
    0xFBBF,
    0xEB9E,
    0x9B79,
    0x8B58,
    0xBB3B,
    0xAB1A,
    0x6CA6,
    0x7C87,
    0x4CE4,
    0x5CC5,
    0x2C22,
    0x3C03,
    0x0C60,
    0x1C41,
    0xEDAE,
    0xFD8F,
    0xCDEC,
    0xDDCD,
    0xAD2A,
    0xBD0B,
    0x8D68,
    0x9D49,
    0x7E97,
    0x6EB6,
    0x5ED5,
    0x4EF4,
    0x3E13,
    0x2E32,
    0x1E51,
    0x0E70,
    0xFF9F,
    0xEFBE,
    0xDFDD,
    0xCFFC,
    0xBF1B,
    0xAF3A,
    0x9F59,
    0x8F78,
    0x9188,
    0x81A9,
    0xB1CA,
    0xA1EB,
    0xD10C,
    0xC12D,
    0xF14E,
    0xE16F,
    0x1080,
    0x00A1,
    0x30C2,
    0x20E3,
    0x5004,
    0x4025,
    0x7046,
    0x6067,
    0x83B9,
    0x9398,
    0xA3FB,
    0xB3DA,
    0xC33D,
    0xD31C,
    0xE37F,
    0xF35E,
    0x02B1,
    0x1290,
    0x22F3,
    0x32D2,
    0x4235,
    0x5214,
    0x6277,
    0x7256,
    0xB5EA,
    0xA5CB,
    0x95A8,
    0x8589,
    0xF56E,
    0xE54F,
    0xD52C,
    0xC50D,
    0x34E2,
    0x24C3,
    0x14A0,
    0x0481,
    0x7466,
    0x6447,
    0x5424,
    0x4405,
    0xA7DB,
    0xB7FA,
    0x8799,
    0x97B8,
    0xE75F,
    0xF77E,
    0xC71D,
    0xD73C,
    0x26D3,
    0x36F2,
    0x0691,
    0x16B0,
    0x6657,
    0x7676,
    0x4615,
    0x5634,
    0xD94C,
    0xC96D,
    0xF90E,
    0xE92F,
    0x99C8,
    0x89E9,
    0xB98A,
    0xA9AB,
    0x5844,
    0x4865,
    0x7806,
    0x6827,
    0x18C0,
    0x08E1,
    0x3882,
    0x28A3,
    0xCB7D,
    0xDB5C,
    0xEB3F,
    0xFB1E,
    0x8BF9,
    0x9BD8,
    0xABBB,
    0xBB9A,
    0x4A75,
    0x5A54,
    0x6A37,
    0x7A16,
    0x0AF1,
    0x1AD0,
    0x2AB3,
    0x3A92,
    0xFD2E,
    0xED0F,
    0xDD6C,
    0xCD4D,
    0xBDAA,
    0xAD8B,
    0x9DE8,
    0x8DC9,
    0x7C26,
    0x6C07,
    0x5C64,
    0x4C45,
    0x3CA2,
    0x2C83,
    0x1CE0,
    0x0CC1,
    0xEF1F,
    0xFF3E,
    0xCF5D,
    0xDF7C,
    0xAF9B,
    0xBFBA,
    0x8FD9,
    0x9FF8,
    0x6E17,
    0x7E36,
    0x4E55,
    0x5E74,
    0x2E93,
    0x3EB2,
    0x0ED1,
    0x1EF0,
  ];

  /// 요청 패킷 생성 함수
  ///
  /// [piId]: Picking Indicator ID (1 ~ 99)
  /// [command]: 전송할 명령어 (ENUM)
  /// [attribute]: LED 등의 속성 값 (Optional, Command F,V,S,W,w,X 등에서 사용)
  /// [data]: 표시할 데이터 문자열 (Optional)
  Uint8List createPacket({
    required int piId,
    required PiCommand command,
    int attribute = 0,
    String data = "",
  }) {
    switch (command) {
      case PiCommand.f:
      case PiCommand.v:
      case PiCommand.s:
        return _makeCommandType1(piId, command.toByte(), attribute, data);
      case PiCommand.wUpper:
      case PiCommand.wLower:
      case PiCommand.x:
        return _makeCommandType2(piId, command.toByte(), attribute, data);
      case PiCommand.q:
      case PiCommand.r:
      case PiCommand.e:
        return _makeCommandType3(
          piId,
          command.toByte(),
        ); // 'E'도 Type3 형식(파라미터 없음)
    }
  }

  /// ACK 패킷 생성 함수
  Uint8List createAckPacket(int piId) {
    List<int> buffer = [];
    buffer.add(ACK);
    // PI ID를 2자리 HEX 문자열로 변환하여 추가
    String hexPiId = piId.toRadixString(16).padLeft(2, '0').toUpperCase();
    buffer.addAll(hexPiId.codeUnits);
    return Uint8List.fromList(buffer);
  }

  // --- Internal Packet Builders ---

  /// Type 1 패킷 생성 (F, V, S 등 고정길이 데이터)
  Uint8List _makeCommandType1(
    int piId,
    int cmdByte,
    int attribute,
    String data,
  ) {
    // 데이터 6자리 맞춤 (padding space)
    String dspData =
        data.length > 6
            ? data.substring(data.length - 6)
            : data.padLeft(6, ' ');

    List<int> buffer = [];
    buffer.add(STX);
    String hexPiId = piId.toRadixString(16).padLeft(2, '0').toUpperCase();
    buffer.addAll(hexPiId.codeUnits);
    buffer.add(cmdByte);
    buffer.add('1'.codeUnitAt(0)); // 선반 번호 (고정)
    buffer.add('0'.codeUnitAt(0)); // 수량 수정 범위 (고정)
    buffer.add(attribute);
    buffer.addAll(utf8.encode(dspData));
    buffer.add(ETX);

    _addCRC16(buffer);
    return Uint8List.fromList(buffer);
  }

  /// Type 2 패킷 생성 (W, w, X 등 가변길이 데이터)
  Uint8List _makeCommandType2(
    int piId,
    int cmdByte,
    int attribute,
    String data,
  ) {
    // 데이터 12자리 제한
    String dspData = data.length > 12 ? data.substring(data.length - 12) : data;
    if (dspData.isEmpty) dspData = ' ';

    String hexLength = dspData.length.toRadixString(16).toUpperCase();

    List<int> buffer = [];
    buffer.add(STX);
    String hexPiId = piId.toRadixString(16).padLeft(2, '0').toUpperCase();
    buffer.addAll(hexPiId.codeUnits);
    buffer.add(cmdByte);
    buffer.add('1'.codeUnitAt(0)); // 선반 번호
    buffer.add(hexLength.codeUnitAt(0)); // 데이터 길이 (HEX Char)
    buffer.add(attribute);
    buffer.addAll(utf8.encode(dspData));
    buffer.add(ETX);

    _addCRC16(buffer);
    return Uint8List.fromList(buffer);
  }

  /// Type 3 패킷 생성 (Q, R, E 등 데이터 없음)
  Uint8List _makeCommandType3(int piId, int cmdByte) {
    List<int> buffer = [];
    buffer.add(STX);
    String hexPiId = piId.toRadixString(16).padLeft(2, '0').toUpperCase();
    buffer.addAll(hexPiId.codeUnits);
    buffer.add(cmdByte);
    buffer.add(ETX);

    _addCRC16(buffer);
    return Uint8List.fromList(buffer);
  }

  /// CRC16 계산 및 추가
  void _addCRC16(List<int> buffer) {
    int crc = _calculateCRC16(Uint8List.fromList(buffer));
    buffer.add((crc >> 8) & 0xFF); // 상위 바이트
    buffer.add(crc & 0xFF); // 하위 바이트
  }

  /// CRC16 계산 로직 (CCITT)
  int _calculateCRC16(Uint8List data) {
    int crc = 0x0000;
    for (int byte in data) {
      crc = ((crc << 8) ^ _tblCRC16[((crc >> 8) ^ byte) & 0xFF]) & 0xFFFF;
    }
    return crc;
  }

  /// 패킷 유효성 검사 (CRC 체크)
  bool validateCRC(Uint8List packet) {
    if (packet.length < 2) return false;
    // 마지막 2바이트 제외하고 계산
    int calculated = _calculateCRC16(packet.sublist(0, packet.length - 2));
    int received = (packet[packet.length - 2] << 8) | packet[packet.length - 1];
    return calculated == received;
  }

  /// 수신 데이터가 완전한 패킷인지 확인
  /// 반환값: (완전한 패킷 여부, 패킷 길이) - 패킷이 불완전하면 (false, 0)
  (bool, int) checkPacketComplete(Uint8List receivedData) {
    if (receivedData.isEmpty) return (false, 0);

    // 1. ACK/NAK 단순 응답 확인 (3바이트)
    // 구조: [ACK/NAK, ID1, ID2]
    if (receivedData[0] == ACK || receivedData[0] == NAK) {
      if (receivedData.length >= 3) {
        return (true, 3);
      }
      return (false, 0);
    }

    // 2. 일반 패킷 (STX ... ETX + CRC(2byte))
    if (receivedData[0] == STX) {
      // ETX 찾기 (여러 개일 수 있으므로 뒤에서부터 탐색하거나 구조적 파싱 필요)
      // 문제: 데이터 중간에 ETX값(0x03)이 포함될 수 있는가?
      // -> 데이터는 ASCII 텍스트로 오므로 0x03이 없을 것으로 가정.
      // -> 패킷 구조상 ETX는 CRC 직전에 위치함. 즉, 끝에서 3번째 바이트여야 함.
      //    [STX, ..., ETX, CRC_H, CRC_L]

      // 최소 길이: STX, ID1, ID2, CMD, ETX, CRC1, CRC2 = 7 bytes
      if (receivedData.length < 7) return (false, 0);

      // 마지막 바이트가 CRC Low라고 가정하고 역추적
      // 현재 수신된 데이터 중 ETX가 있는지 확인
      // 주의: receivedData는 누적 버퍼일 수 있음.

      // 버퍼 내에서 STX로 시작하는 첫 패킷의 끝을 찾아야 함.
      // 여기서는 버퍼의 시작이 STX라고 가정 (외부에서 잘라서 준다고 가정)

      // ETX + 2(CRC) 길이까지 데이터가 왔는지 확인
      for (int i = 1; i < receivedData.length - 2; i++) {
        if (receivedData[i] == ETX) {
          int packetLen = i + 1 + 2; // ETX index + 1(Length) + 2(CRC)
          if (receivedData.length >= packetLen) {
            return (true, packetLen);
          }
        }
      }
    }

    return (false, 0);
  }

  /// 응답 데이터 파싱하여 Status 객체 반환
  PickingIndicatorStatus parseResponse(
    Uint8List packet,
    PiCommand sentCommand,
  ) {
    // 1. ACK/NAK 처리
    if (packet[0] == ACK) {
      // ACK 수신은 보통 성공이지만, Status 객체로는 '성공' 의미
      return PickingIndicatorStatus(
        isEnd: true,
      ); // 문맥에 따라 해석 필요. isCommSuccess는 Service레벨에서 처리.
    }
    if (packet[0] == NAK) {
      throw Exception("NAK Received");
    }

    // 2. STX 패킷 처리
    if (packet[0] == STX) {
      if (!validateCRC(packet)) {
        throw Exception("CRC Verification Failed");
      }

      // 명령어 바이트 (인덱스 3: STX, ID1, ID2, CMD)
      int cmdByte = packet[3];

      // 'r': Read Response
      if (cmdByte == 'r'.codeUnitAt(0)) {
        // [STX(1), ID(2), CMD(1), 1(1), 1(1), DATA(6), ETX(1), CRC(2)] = 15 bytes??
        // 기존 코드: rxCount >= 14
        // 인덱스: 0, 1-2, 3, 4, 5, 6-11(Data), 12(ETX)
        // 기존: rxBuffer[12] == ETX. -> 총 13바이트까지 인덱스? -> 길이 13+2=15?
        // 기존 코드 재확인: sublist(6, 12) -> 6,7,8,9,10,11 (6 bytes).
        // 기존 코드: if (rxCount >= 14) ...

        // Type 1 Response (Data 포함) - '1', '1' 서브커맨드 확인
        // index 4: '1', index 5: '1'
        if (packet.length >= 14 &&
            packet[4] == '1'.codeUnitAt(0) &&
            packet[5] == '1'.codeUnitAt(0)) {
          String data = String.fromCharCodes(packet.sublist(6, 12));
          return PickingIndicatorStatus(isEnd: true, data: data);
        }

        // Type 0 Response (No Data, Full/Empty check?)
        // 기존 코드: rxCount >= 7. [STX, ID, CMD, '0', ETX, CRC]
        // index 4: '0'. index 5: ETX.
        if (packet.length >= 7 && packet[4] == '0'.codeUnitAt(0)) {
          // '1', '8' 체크는 R response에서 있었음. (Type 1의 경우)
          // 기존 코드 로직을 보면 R 응답에서 sub command에 따라 분기함.
          return PickingIndicatorStatus(isEnd: true);
        }
      }

      // 'q': Status Check Response
      if (cmdByte == 'q'.codeUnitAt(0)) {
        // [STX, ID, CMD, STATE, ETX, CRC]
        // STATE: 'A'(End) or '`'(Sensor)
        // 기존 코드: rxCount >= 8 (STX, ID1, ID2, q, STATE, ETX, CRC1, CRC2)
        if (packet.length >= 8) {
          int state = packet[4];
          // && 0x40: 작업 완료
          // && 0x41: 1단 작업완료
          // && 0x42: 2단 작업완료
          // && 0x44: 3단 작업완료
          // && 0x48: 4단 작업완료
          // && 0x50: 5단 작업완료
          // && 0x80: Full
          // && 0x20: Sensor
          bool isEnd = (state & 0x5F) >= 0x41 && (state & 0x5F) <= 0x5F;
          bool isSensor = (state & 0x20) == 0x20;
          bool isFull = (state & 0x80) == 0x80;
          return PickingIndicatorStatus(
            isEnd: isEnd,
            isSensorDetection: isSensor,
            isFull: isFull,
          );
        }
      }
    }

    // 알 수 없는 패킷
    return PickingIndicatorStatus();
  }
}
