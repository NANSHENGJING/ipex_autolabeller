import 'dart:convert';
import 'dart:typed_data';
import 'package:pyraon_dpc_m/util/logger.dart';

import '../../../models/bcu_model.dart';

/// BCU 통신 프로토콜 처리 클래스
class BcuProtocol {
  static const int STX = 0x02;
  static const int ETX = 0x03;
  static const int ACK = 0x06;
  static const int NAK = 0x15;
  static const int BCU_CMD_P = 80; // 'P'

  // CRC16-CCITT 룩업 테이블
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

  /// BCU 요청 패킷 생성
  /// [bcuId]: BCU ID (0~255), [piId]: PI ID (0~255), [command]: 명령어
  Uint8List createPacket({
    required int bcuId,
    required int piId,
    required BcuCommand command,
    int attribute = 0,
    String data = "",
  }) {
    switch (command) {
      case BcuCommand.f:
      case BcuCommand.v:
      case BcuCommand.s:
        return _makeCommandType1(
          bcuId,
          piId,
          command.toByte(),
          attribute,
          data,
        );
      case BcuCommand.wUpper:
      case BcuCommand.wLower:
      case BcuCommand.x:
        return _makeCommandType2(
          bcuId,
          piId,
          command.toByte(),
          attribute,
          data,
        );
      case BcuCommand.q:
      case BcuCommand.r:
      case BcuCommand.e:
        return _makeCommandType3(bcuId, piId, command.toByte());
    }
  }

  /// ACK 패킷 생성 함수
  Uint8List createAckPacket(int bcuId, int piId) {
    List<int> buffer = [];
    buffer.add(ACK);
    // BCUID: 2자리 HEX 문자열로 변환
    String hexBcuId = bcuId.toRadixString(16).padLeft(2, '0').toUpperCase();
    buffer.addAll(hexBcuId.codeUnits);
    // PI ID: 2자리 HEX 문자열로 변환
    String hexPiId = piId.toRadixString(16).padLeft(2, '0').toUpperCase();
    buffer.addAll(hexPiId.codeUnits);
    return Uint8List.fromList(buffer);
  }

  // 패킷 빌더

  /// Type 1 (고정 길이): [STX][BCUID][BCUCMD][ID][CMD][DATA][ETX][CRC]
  Uint8List _makeCommandType1(
    int bcuId,
    int piId,
    int cmdByte,
    int attribute,
    String data,
  ) {
    String dspData =
        data.length > 6
            ? data.substring(data.length - 6)
            : data.padLeft(6, ' ');

    List<int> buffer = [];
    buffer.add(STX);
    _addId(buffer, bcuId); // BCUID
    buffer.add(BCU_CMD_P); // BCUCMD 'P'
    _addId(buffer, piId); // ID
    buffer.add(cmdByte); // CMD
    buffer.add('1'.codeUnitAt(0));
    buffer.add('0'.codeUnitAt(0));
    buffer.add(attribute);
    buffer.addAll(utf8.encode(dspData)); // DATA
    buffer.add(ETX);

    _addCRC16(buffer);
    return Uint8List.fromList(buffer);
  }

  /// Type 2 (Variable Length)
  /// [STX][BCUID][BCUCMD][ID][CMD][DATA][ETX][CRC]
  Uint8List _makeCommandType2(
    int bcuId,
    int piId,
    int cmdByte,
    int attribute,
    String data,
  ) {
    String dspData = data.length > 12 ? data.substring(data.length - 12) : data;
    if (dspData.isEmpty) dspData = ' ';
    String hexLength = dspData.length.toRadixString(16).toUpperCase();

    List<int> buffer = [];
    buffer.add(STX);
    _addId(buffer, bcuId); // BCUID
    buffer.add(BCU_CMD_P); // BCUCMD 'P'
    _addId(buffer, piId); // ID
    buffer.add(cmdByte); // CMD
    buffer.add('1'.codeUnitAt(0));
    buffer.add(hexLength.codeUnitAt(0));
    buffer.add(attribute);
    buffer.addAll(utf8.encode(dspData)); // DATA
    buffer.add(ETX);

    _addCRC16(buffer);
    return Uint8List.fromList(buffer);
  }

  /// Type 3 (No Data)
  /// [STX][BCUID][CMD][ID][ETX][CRC]
  Uint8List _makeCommandType3(int bcuId, int piId, int cmdByte) {
    List<int> buffer = [];
    buffer.add(STX);
    _addId(buffer, bcuId); // BCUID
    // No BCUCMD for this type
    buffer.add(cmdByte); // CMD
    _addId(buffer, piId); // ID
    buffer.add(ETX);

    _addCRC16(buffer);
    return Uint8List.fromList(buffer);
  }

  /// Helper to add 2-byte HEX ID
  void _addId(List<int> buffer, int id) {
    String hexId = id.toRadixString(16).padLeft(2, '0').toUpperCase();
    buffer.addAll(hexId.codeUnits);
  }

  void _addCRC16(List<int> buffer) {
    int crc = _calculateCRC16(Uint8List.fromList(buffer));
    buffer.add((crc >> 8) & 0xFF);
    buffer.add(crc & 0xFF);
  }

  int _calculateCRC16(Uint8List data) {
    int crc = 0x0000;
    for (int byte in data) {
      crc = ((crc << 8) ^ _tblCRC16[((crc >> 8) ^ byte) & 0xFF]) & 0xFFFF;
    }
    return crc;
  }

  // --- Rx/Parsing ---

  bool validateCRC(Uint8List packet) {
    if (packet.length < 2) return false;
    int calculated = _calculateCRC16(packet.sublist(0, packet.length - 2));
    int received = (packet[packet.length - 2] << 8) | packet[packet.length - 1];
    return calculated == received;
  }

  /// 수신 데이터가 완전한 패킷인지 확인
  /// 수신 버퍼가 완전한 패킷인지 확인. 반환: (완성 여부, 패킷 길이)
  (bool, int) checkPacketComplete(Uint8List receivedData) {
    if (receivedData.isEmpty) return (false, 0);

    // 1. ACK/NAK 응답: [ACK/NAK][BCUID_H][BCUID_L][ID_H][ID_L] (5바이트)
    if (receivedData[0] == ACK || receivedData[0] == NAK) {
      if (receivedData.length >= 5) {
        return (true, 5);
      }
      return (false, 0);
    }

    // 2. 일반 패킷: [STX][BCUID_H][BCUID_L][...][ETX][CRC_H][CRC_L]
    if (receivedData[0] == STX) {
      // 최소 길이: STX(1)+BCUID(2)+ID(2)+CMD(1)+ETX(1)+CRC(2) = 9
      if (receivedData.length < 9) {
        return (false, 0);
      }

      // ETX + CRC 위치 탐색
      for (int i = 1; i < receivedData.length - 2; i++) {
        if (receivedData[i] == ETX) {
          int packetLen = i + 3; // ETX 인덱스 + ETX(1) + CRC(2)
          if (receivedData.length >= packetLen) {
            return (true, packetLen);
          }
        }
      }
    }
    return (false, 0);
  }

  /// BCU 응답 데이터 파싱
  /// [packet]: checkPacketComplete로 검증된 전체 패킷
  /// [sentCommand]: 보낸 명령어 (Optional context)
  BcuStatus parseResponse(Uint8List packet) {
    if (packet.isEmpty) return BcuStatus();

    // 1. ACK/NAK Check
    if (packet[0] == ACK) {
      // [ACK][BCUID][BCUID][ID][ID]
      // If we want to validate IDs we can, but usually ACK is enough.
      return BcuStatus(isEnd: true);
    }
    if (packet[0] == NAK) {
      throw Exception("NAK Received");
    }

    // 2. STX Packet parsing
    if (packet[0] == STX) {
      if (!validateCRC(packet)) {
        throw Exception("CRC Verification Failed");
      }

      // Structure: [STX][BCUID_H][BCUID_L][CMD][PIID_H][PIID_L][...][ETX][CRC]
      // Indices:    0    1        2         3        4        5

      // Extract BCU ID (Optional check)
      // String bcuIdHex = String.fromCharCodes(packet.sublist(1, 3));

      // Extract PI ID (Optional check)
      // String piIdHex = String.fromCharCodes(packet.sublist(3, 5));

      int cmdByte = packet[3];

      // 'r': Read Response
      if (cmdByte == 'r'.codeUnitAt(0)) {
        // BCU Type 1 Response (Has Data)
        // [STX][BCU1][BCU2][CMD][PIID_H][PIID_L][D1...D6][ETX][CRC]
        // Len: 1+2+2+1+1+1+6+1+2 = 17 bytes

        // Check sub-commands '1','1' at index 6, 7
        if (packet.length >= 17 &&
            packet[6] == '1'.codeUnitAt(0) &&
            packet[7] == '1'.codeUnitAt(0)) {
          String data = String.fromCharCodes(packet.sublist(8, 14));
          return BcuStatus(isEnd: true, data: data);
        }

        // Check Type 0 Response (No Data)
        // [STX][BCU1][BCU2][CMD][PIID_H][PIID_L][0][ETX][CRC]
        // Len: 1+2+2+1+1+1+2 = 10 bytes
        if (packet.length >= 10 && packet[6] == '0'.codeUnitAt(0)) {
          return BcuStatus(isEnd: true);
        }
      }

      // 'q': Status Check Response
      // [STX][BCU1][BCU2][CMD][PIID_H][PIID_L][STATE][ETX][CRC]
      // Len: 1+2+2+1+1+1+2 = 10 bytes
      if (cmdByte == 'q'.codeUnitAt(0)) {
        if (packet.length >= 10) {
          int state = packet[6];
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

          if (isEnd || isSensor || isFull) {
            AppLogger.d(
              "BCU Status: End: $isEnd, Sensor: $isSensor, Full: $isFull",
            );
          }

          return BcuStatus(
            isEnd: isEnd,
            isSensorDetection: isSensor,
            isFull: isFull,
          );
        }
      }
    }

    return BcuStatus();
  }
}
