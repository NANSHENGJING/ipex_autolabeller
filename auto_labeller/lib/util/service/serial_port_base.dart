import 'dart:convert';
import 'dart:typed_data';

import '../../models/comm_rslt.dart';
import '../../util/logger.dart';
import '../../util/service/picking_indicator_status.dart';

// SerialPortBase 클래스
class SerialPortBase {
  void reset() {}

  void dispose() async {}

  // PI 점등/점멸 (PI_ON 메서드 - 시리얼 통신은 예시로 생략)
  Future<bool> piOn(int piId, int command, int attribute, String data) async {
    return true;
  }

  // PI 소등 (PI_OFF 메서드)
  Future<bool> piOff(int piId) async {
    return true;
  }

  /// ACK를 전송한다.
  ///
  /// [piId] PI ID (10진수)
  /// 반환값: ACK 전송 성공 여부
  Future<bool> sendACK(int piId) async {
    return true;
  }

  /// 통신을 시도한다.
  /// [txBuffer] 송신 데이터
  Future<CommRslt> communication(txBuffer) async {
    return CommRslt(
      isCommSuccess: false,
      commRecvData: [],
      commErrMessage: "commErrMessage",
      commErrException: Exception("commErrException"),
    );
  }

  Future<void> write(Uint8List data) async {}

  // 작업지시 유형1 프로토콜 생성 (MakeCommand_Type1)
  Uint8List makeCommandType1(int piId, int command, int attribute, String data) {
    final String dspData =
        data.length > 6 ? data.substring(data.length - 6) : data.padLeft(6, ' ');
    final List<int> buffer = [];

    // 프로토콜 생성
    buffer.add(Constants.STX); // STX
    final String hexPiId = piId.toRadixString(16).padLeft(2, '0').toUpperCase();
    buffer.add(hexPiId.codeUnitAt(0)); // PI ID 첫 번째 바이트
    buffer.add(hexPiId.codeUnitAt(1)); // PI ID 두 번째 바이트
    buffer.add(command); // 명령어
    buffer.add('1'.codeUnitAt(0)); // 선반 번호
    buffer.add('0'.codeUnitAt(0)); // 수량 수정 범위
    buffer.add(attribute); // 램프 동작 모드
    buffer.addAll(utf8.encode(dspData)); // 작업 데이터
    buffer.add(Constants.ETX); // ETX

    // CRC16 추가 (별도 구현 필요)
    _addCRC16(buffer);

    return Uint8List.fromList(buffer);
  }

  // 작업지시 유형2 프로토콜 생성 (MakeCommand_Type2)
  Uint8List makeCommandType2(int piId, int command, int attribute, String data) {
    String dspData = data.length > 12 ? data.substring(data.length - 12) : data;
    if (dspData.isEmpty) dspData = ' ';

    final String hexLength = dspData.length.toRadixString(16).toUpperCase();
    final List<int> buffer = [];

    // 프로토콜 생성
    buffer.add(Constants.STX);
    final String hexPiId = piId.toRadixString(16).padLeft(2, '0').toUpperCase();
    buffer.add(hexPiId.codeUnitAt(0));
    buffer.add(hexPiId.codeUnitAt(1));
    buffer.add(command);
    buffer.add('1'.codeUnitAt(0)); // 선반 번호
    buffer.add(hexLength.codeUnitAt(0)); // 데이터 길이
    buffer.add(attribute);
    buffer.addAll(utf8.encode(dspData));
    buffer.add(Constants.ETX);

    // CRC16 추가
    _addCRC16(buffer);

    return Uint8List.fromList(buffer);
  }

  // 상태 조회 및 초기화 프로토콜 생성 (MakeCommand_Type3)
  Uint8List makeCommandType3(int piId, int command) {
    final List<int> buffer = [];

    buffer.add(Constants.STX);
    final String hexPiId = piId.toRadixString(16).padLeft(2, '0').toUpperCase();
    buffer.add(hexPiId.codeUnitAt(0));
    buffer.add(hexPiId.codeUnitAt(1));
    buffer.add(command);
    buffer.add(Constants.ETX);

    _addCRC16(buffer);

    return Uint8List.fromList(buffer);
  }

  // CRC16 추가 (AddCRC16)
  void _addCRC16(List<int> buffer) {
    final int crc = _calculateCRC16(Uint8List.fromList(buffer));
    buffer.add((crc >> 8) & 0xFF); // 상위 바이트
    buffer.add(crc & 0xFF); // 하위 바이트
  }

  // CRC16 계산 로직
  int _calculateCRC16(Uint8List data) {
    int crc = 0x0000;
    for (int byte in data) {
      crc = ((crc << 8) ^ Constants.Tbl_CRC16_CCITT[(crc >> 8) ^ byte]) & 0xFFFF;
    }
    return crc;
  }

  void writeLog(Object level, String message) {
    // debugPrint("$level: $message");
    AppLogger.d("$level: $message");
  }

  Future<PickingIndicatorStatus?> getStatus(int piId, int command) async {
    PickingIndicatorStatus? status;
    Uint8List? commandBytes;

    // 명령어에 따라 바이트 배열 생성
    switch (command) {
      case 81: // 'Q'
      case 82: // 'R'
        commandBytes = makeCommandType3(piId, command);
        break;
    }

    // 명령어에 따라 바이트 배열 생성
    switch (command) {
      case 81: // 'Q'
      case 82: // 'R'
        commandBytes = makeCommandType3(piId, command);
        break;
    }

    await Future.delayed(const Duration(milliseconds: 30)); // 약간의 딜레이 추가

    try {
      final CommRslt result = await communication(commandBytes);

      if (result.isCommSuccess) {
        status = PickingIndicatorStatus(
          isEnd: false,
          isFull: false,
          isSencerDetection: false,
          data: '',
        );

        switch (command) {
          case 81: // 'Q'
            switch (result.commRecvData[4]) {
              case 65: // 'A'
                status.isEnd = true;
                break;
              case 96: // '`'
                status.isSencerDetection = true;
                break;
            }
            break;

          case 82: // 'R'
            switch (result.commRecvData[4]) {
              case 49: // '1'
                if (result.commRecvData[5] == 56) {
                  // '8'
                  status.isFull = true;
                } else {
                  status.isEnd = true;
                  status.data = String.fromCharCodes(
                    result.commRecvData.sublist(6, 12),
                  ); // 6~11 인덱스 (6글자)
                }
                break;
            }
            break;
        }

        // 작업 완료 또는 센서 감지 시 ACK 전송
        if (status.isEnd || status.isSencerDetection) {
          await sendACK(piId);
        }
      } else {
        throw Exception('${result.commErrorMessage} in getStatus');
        // return null;
      }
    } catch (e) {
      // return null; // 예외 발생 시 null 반환
      throw Exception(e);
    }

    return status;
  }

  /// CRC16을 붙인다.
  ///
  /// [message] 데이터
  /// [crc16Table] CRC16 테이블 데이터
  void addCRC16(List<int> message, List<int> crc16Table) {
    int crc16 = 0;

    for (int data in message) {
      crc16 = ((crc16 << 8) ^ crc16Table[((crc16 >> 8) ^ data) & 0xFF]) & 0xFFFF;
    }

    message.add((crc16 >> 8) & 0xFF); // 상위 8비트
    message.add(crc16 & 0xFF); // 하위 8비트
  }

  /// CRC16 검증
  ///
  /// [rxData] 데이터
  /// [crc16Table] CRC16 테이블 데이터
  /// 반환값: CRC16 검증 결과
  bool checkCRC16(List<int> rxData, List<int> crc16Table) {
    int crc16 = 0;

    for (int seq = 0; seq < rxData.length - 2; seq++) {
      crc16 = ((crc16 << 8) ^ crc16Table[((crc16 >> 8) ^ rxData[seq]) & 0xFF]) & 0xFFFF;
    }

    return (rxData[rxData.length - 2] == ((crc16 >> 8) & 0xFF)) &&
        (rxData[rxData.length - 1] == (crc16 & 0xFF));
  }
}
