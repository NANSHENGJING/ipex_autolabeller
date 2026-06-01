import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_libserialport/flutter_libserialport.dart';

import '../../models/comm_rslt.dart';
import '../../util/service/picking_indicator_status.dart';
import '../../util/service/serial_port_base.dart';

// PickingIndicator 클래스
class PickingIndicator extends SerialPortBase {
  PickingIndicator({
    required this.portName,
    // required this.baudRate,
    // required this.parityBit,
    // required this.stopBit,
    // required this.dataBit,
    this.timeoutMillis = 1000,
    this.retryCount = 3,
  }) {
    try {
      serialPort = SerialPort(portName);

      serialPort.openReadWrite();

      final config = SerialPortConfig();
      config.baudRate = 115200;
      config.bits = 8;
      config.parity = SerialPortParity.none;
      config.stopBits = 1;
      config.xonXoff = 0;
      config.rts = 1;
      config.cts = 0;
      config.dsr = 0;
      config.dtr = 1;
      serialPort.config = config;
      config.dispose();

      // serialPort.openReadWrite();
    } catch (e) {
      debugPrint('PI ${serialPort.name} OPEN 오류 : ${e.toString()}');
    }
  }
  final String portName;
  // final int baudRate;
  // final String parityBit;
  // final String stopBit;
  // final int dataBit;
  int timeoutMillis = 1000;
  int retryCount = 3;

  // SerialPort serialPort;
  late SerialPort serialPort = SerialPort(portName);
  late List<int> tblCRC16 = Constants.Tbl_CRC16_CCITT;

  @override
  void reset() {
    try {
      serialPort.close();

      serialPort = SerialPort(portName);

      serialPort.openReadWrite();

      final config = SerialPortConfig();
      config.baudRate = 115200;
      config.bits = 8;
      config.parity = SerialPortParity.none;
      config.stopBits = 1;
      config.xonXoff = 0;
      config.rts = 1;
      config.cts = 0;
      config.dsr = 0;
      config.dtr = 1;
      serialPort.config = config;
      config.dispose();
      // flutter의 serial port 라이브러리는 openReadWrite()를 호출하고 설정을 해야 사용이 가능하기 때문에 위치이동함
      // serialPort.openReadWrite();
    } catch (e) {
      debugPrint('PI ${serialPort.name} OPEN 오류 : ${e.toString()}');
    }
  }

  @override
  void dispose() async {
    try {
      if (serialPort.isOpen) {
        serialPort.close();
        // serialPort.dispose();
      }
    } catch (e) {
      debugPrint('PI ${serialPort.name} CLOSE 오류 : ${e.toString()}');
    }
  }

  /// ACK를 전송한다.
  ///
  /// [piId] PI ID (10진수)
  /// 반환값: ACK 전송 성공 여부
  @override
  Future<bool> sendACK(int piId) async {
    // 시리얼 포트 객체 (외부에서 주입 또는 클래스 멤버로 가정)
    final SerialPort serialPort = SerialPort('COM1'); // 실제 포트 이름으로 대체 필요

    // 연결 상태 확인
    if (!serialPort.isOpen) {
      try {
        // serialPort.openReadWrite(); // 읽기/쓰기 모드로 포트 열기
        reset();
      } catch (e) {
        // 로그 이벤트 발생
        writeLog(LogLevel.fatal, "PI ${serialPort.name} OPEN 오류 : ${e.toString()}");
        return false; // 통신 실패 리턴
      }
    }

    // ACK 커맨드 생성
    final List<int> ack = [];

    ack.add(Constants.ACK); // ACK
    final String piIdHex =
        piId.toRadixString(16).padLeft(2, '0').toUpperCase(); // 10진수를 2자리 16진수로 변환
    ack.add(piIdHex.codeUnitAt(0)); // PI ID 첫 번째 바이트
    ack.add(piIdHex.codeUnitAt(1)); // PI ID 두 번째 바이트

    try {
      // ACK 전송
      serialPort.write(Uint8List.fromList(ack));

      // 로그 이벤트 발생
      writeLog(
        LogLevel.info,
        "PI_ID(${piId.toString().padLeft(2, '0')}) 통신포트(${serialPort.name}) ACK 송신:$ack}",
      );
    } catch (e) {
      // 로그 이벤트 발생
      writeLog(
        LogLevel.fatal,
        "PI_ID(${piId.toString().padLeft(2, '0')}) 통신포트(${serialPort.name}) ACK 송신실패:$ack-[${e.toString()}]",
      );
      return false;
    }

    return true;
  }

  // PI 점등/점멸 (PI_ON 메서드 - 시리얼 통신은 예시로 생략)
  @override
  Future<bool> piOn(int piId, int command, int attribute, String data) async {
    Uint8List? commandBytes;
    switch (command) {
      case 70: // F
      case 83: // S
      case 86: // V
        commandBytes = makeCommandType1(piId, command, attribute, data);
        break;
      case 87: // W
      case 88: // X
      case 119: // w
        commandBytes = makeCommandType2(piId, command, attribute, data);
        break;
      default:
        debugPrint('정의되지 않은 명령어: $command');
        return false;
    }

    return communication(commandBytes).then((CommRslt result) {
      if (result.isCommSuccess) {
        return true;
      } else {
        debugPrint('통신 실패: ${result.commErrorMessage}');
        return false;
      }
    });
  }

  // PI 소등 (PI_OFF 메서드)
  @override
  Future<bool> piOff(int piId) async {
    final Uint8List commandBytes = makeCommandType3(piId, 'E'.codeUnitAt(0));

    return communication(commandBytes).then((CommRslt result) {
      if (result.isCommSuccess) {
        return true;
      } else {
        debugPrint('통신 실패: ${result.commErrorMessage}');
        return false;
      }
    });
  }

  int writeBuffer(SerialPort serialPort, Uint8List txBuffer) {
    debugPrint("작성할 바이트: ${txBuffer.length}");
    int totalBytesWritten = 0;
    int offset = 0;

    while (totalBytesWritten < txBuffer.length) {
      final bytesWritten = serialPort.write(txBuffer.sublist(offset));
      // if (bytesWritten <= 0) {
      //   debugPrint("더 이상 데이터를 쓸 수 없습니다: ${SerialPort.lastError}");
      //   break;
      // }
      totalBytesWritten += bytesWritten;
      offset += bytesWritten;

      debugPrint("작성된 바이트: $bytesWritten, 총: $totalBytesWritten");
    }

    return totalBytesWritten;
  }

  /// 통신을 시도한다.
  /// [txBuffer] 송신 데이터
  @override
  Future<CommRslt> communication(txBuffer) async {
    int lastCommSeq = 0;

    // 연결 상태 확인
    if (!serialPort.isOpen) {
      try {
        // serialPort.dispose();
        // serialPort = SerialPort(portName);
        // serialPort.openReadWrite();
        reset();
      } catch (ex) {
        // 로그 이벤트 발생
        writeLog(LogLevel.fatal, "PI ${serialPort.name} OPEN 오류 : ${ex.toString()}");

        // 통신 실패 리턴
        return CommRslt(
          isCommSuccess: false,
          commRecvData: [],
          commErrMessage: "PI ${serialPort.name} 오픈 오류",
          commErrException: ex is Exception ? ex : Exception(ex.toString()),
        );
      }
    }

    try {
      // 통신 결과를 저장할 배열 생성
      final List<CommRslt?> commResults = List.filled(retryCount, null);

      // PI ID 획득
      final String piId = String.fromCharCodes([txBuffer[1], txBuffer[2]]);

      // 통신 명령어 획득
      final String cmd = String.fromCharCode(txBuffer[3]);

      // 재시도 횟수만큼 루프를 돌면서 통신 시도
      for (int retrySeq = 0; retrySeq < retryCount; retrySeq++) {
        lastCommSeq = retrySeq;

        // 로그 이벤트 발생
        writeLog(
          LogLevel.info,
          "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 시도.",
        );

        // 송수신 버퍼 클리어
        serialPort.flush();

        try {
          // 프로토콜 전송
          final byteWritten = serialPort.write(
            Uint8List.fromList(txBuffer),
            timeout: timeoutMillis,
          );

          // final byteWritten = writeBuffer(
          //   serialPort,
          //   Uint8List.fromList(txBuffer),
          // );

          // 로그 이벤트 발생
          writeLog(
            LogLevel.info,
            "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 송신완료:$txBuffer} : $byteWritten",
          );
        } catch (ex) {
          // 통신 결과 저장
          commResults[lastCommSeq] = CommRslt(
            isCommSuccess: false,
            commRecvData: [],
            commErrMessage: "PI_ID($piId 통신포트(${serialPort.name}) 명령어($cmd) 송신실패",
            commErrException: ex is Exception ? ex : Exception(ex.toString()),
          );

          // 로그 이벤트 발생
          writeLog(
            LogLevel.fatal,
            "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 송신실패:$txBuffer-[${ex.toString()}]",
          );

          // 다시 시도
          continue;
        }

        final DateTime startTime = DateTime.now();
        final List<int> rxBuffer = List.filled(256, 0);
        int rxCount = 0;

        while (true) {
          // 읽을 수 있는 수신값의 길이를 획득
          Uint8List received;
          int readCount;

          // 읽을 수 있는 값이 존재할 경우
          // if (readCount > 0) {
          if (serialPort.bytesAvailable > 0) {
            received = serialPort.read(serialPort.bytesAvailable);
            readCount = received.length;

            // 수신버퍼 오버플로우 발생
            if (rxCount + readCount > rxBuffer.length) {
              commResults[lastCommSeq] = CommRslt(
                isCommSuccess: false,
                commRecvData: [],
                commErrMessage:
                    "PI_ID($piId 통신포트(${serialPort.name}) 명령어($cmd) 수신 Overflow 발생",
                commErrException: null,
              );

              writeLog(
                LogLevel.fatal,
                "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 수신실패 : 수신버퍼 Overflow ( BufferSize:${rxBuffer.length}, RxDataSize:${rxCount + readCount} )",
              );

              break; // 재시도
            } else {
              // 수신값을 읽는다
              // final List<int> received = await serialPort.read(readCount);
              for (int i = 0; i < readCount; i++) {
                rxBuffer[rxCount + i] = received[i];
              }
              rxCount += readCount;

              // 송신 메시지의 명령어가 'F', 'V', 'S', 'W', 'w', 'X', 'E' 일 경우
              if (txBuffer[3] == 'F'.codeUnitAt(0) ||
                  txBuffer[3] == 'V'.codeUnitAt(0) ||
                  txBuffer[3] == 'S'.codeUnitAt(0) ||
                  txBuffer[3] == 'W'.codeUnitAt(0) ||
                  txBuffer[3] == 'w'.codeUnitAt(0) ||
                  txBuffer[3] == 'X'.codeUnitAt(0) ||
                  txBuffer[3] == 'E'.codeUnitAt(0)) {
                if (rxCount >= 3) {
                  final List<int> recvData = rxBuffer.sublist(0, rxCount);

                  if (rxBuffer[0] == Constants.ACK &&
                      rxBuffer[1] == txBuffer[1] &&
                      rxBuffer[2] == txBuffer[2]) {
                    commResults[lastCommSeq] = CommRslt(
                      isCommSuccess: true,
                      commRecvData: recvData,
                      commErrMessage:
                          "PI_ID($piId 통신포트(${serialPort.name}) 명령어($cmd) ACK 수신",
                      commErrException: null,
                    );

                    writeLog(
                      LogLevel.info,
                      "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 ACK 수신:$recvData}",
                    );
                  } else if (rxBuffer[0] == Constants.NAK) {
                    commResults[lastCommSeq] = CommRslt(
                      isCommSuccess: false,
                      commRecvData: recvData,
                      commErrMessage:
                          "PI_ID($piId 통신포트(${serialPort.name}) 명령어($cmd) NAK 수신",
                      commErrException: null,
                    );

                    writeLog(
                      LogLevel.error,
                      "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 NAK 수신:$recvData",
                    );
                  } else {
                    commResults[lastCommSeq] = CommRslt(
                      isCommSuccess: false,
                      commRecvData: recvData,
                      commErrMessage:
                          "PI_ID($piId 통신포트(${serialPort.name}) 명령어($cmd) 정의되지 않은 수신",
                      commErrException: null,
                    );

                    writeLog(
                      LogLevel.error,
                      "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 정의되지 않은 수신:$recvData",
                    );
                  }
                  break;
                } else {
                  continue;
                }
              } else if (txBuffer[3] == 'R'.codeUnitAt(0)) {
                if (rxCount >= 14) {
                  final List<int> recvData = rxBuffer.sublist(0, rxCount);

                  if (!checkCRC16(recvData, tblCRC16)) {
                    commResults[lastCommSeq] = CommRslt(
                      isCommSuccess: false,
                      commRecvData: recvData,
                      commErrMessage:
                          "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) 수신 데이터 CRC16 검증 오류",
                      commErrException: null,
                    );

                    writeLog(
                      LogLevel.info,
                      "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 수신 데이터($recvData) CRC16 검증 오류",
                    );
                  } else if (rxBuffer[0] == Constants.STX &&
                      rxBuffer[1] == txBuffer[1] &&
                      rxBuffer[2] == txBuffer[2] &&
                      rxBuffer[3] == 'r'.codeUnitAt(0) &&
                      rxBuffer[4] == '1'.codeUnitAt(0) &&
                      rxBuffer[5] == '1'.codeUnitAt(0) &&
                      rxBuffer[12] == Constants.ETX) {
                    commResults[lastCommSeq] = CommRslt(
                      isCommSuccess: true,
                      commRecvData: recvData,
                      commErrMessage:
                          "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) 데이터 수신 완료",
                      commErrException: null,
                    );

                    writeLog(
                      LogLevel.info,
                      "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 데이터 수신:$recvData",
                    );
                  } else {
                    commResults[lastCommSeq] = CommRslt(
                      isCommSuccess: false,
                      commRecvData: recvData,
                      commErrMessage:
                          "PI_ID($piId 통신포트(${serialPort.name}) 명령어($cmd) 정의되지 않은 수신",
                      commErrException: null,
                    );

                    writeLog(
                      LogLevel.error,
                      "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 정의되지 않은 수신:$recvData",
                    );
                  }
                  break;
                } else if (rxCount >= 7) {
                  final List<int> recvData = rxBuffer.sublist(0, rxCount);

                  if (!checkCRC16(recvData, tblCRC16)) {
                    commResults[lastCommSeq] = CommRslt(
                      isCommSuccess: false,
                      commRecvData: recvData,
                      commErrMessage:
                          "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) 수신 데이터 CRC16 검증 오류",
                      commErrException: null,
                    );

                    writeLog(
                      LogLevel.info,
                      "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 수신 데이터($recvData) CRC16 검증 오류",
                    );
                  } else if (rxBuffer[0] == Constants.STX &&
                      rxBuffer[1] == txBuffer[1] &&
                      rxBuffer[2] == txBuffer[2] &&
                      rxBuffer[3] == 'r'.codeUnitAt(0) &&
                      rxBuffer[4] == '0'.codeUnitAt(0) &&
                      rxBuffer[5] == Constants.ETX) {
                    commResults[lastCommSeq] = CommRslt(
                      isCommSuccess: true,
                      commRecvData: recvData,
                      commErrMessage:
                          "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) 데이터 수신 완료",
                      commErrException: null,
                    );

                    writeLog(
                      LogLevel.info,
                      "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 수신:$recvData",
                    );
                  } else {
                    commResults[lastCommSeq] = CommRslt(
                      isCommSuccess: false,
                      commRecvData: recvData,
                      commErrMessage:
                          "PI_ID($piId 통신포트(${serialPort.name}) 명령어($cmd) 정의되지 않은 수신",
                      commErrException: null,
                    );

                    writeLog(
                      LogLevel.error,
                      "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 정의되지 않은 수신:$recvData",
                    );
                  }
                  break;
                } else {
                  continue;
                }
              } else if (txBuffer[3] == 'Q'.codeUnitAt(0)) {
                if (rxCount >= 8) {
                  final List<int> recvData = rxBuffer.sublist(0, rxCount);

                  if (!checkCRC16(recvData, tblCRC16)) {
                    commResults[lastCommSeq] = CommRslt(
                      isCommSuccess: false,
                      commRecvData: recvData,
                      commErrMessage:
                          "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) 수신 데이터 CRC16 검증 오류",
                      commErrException: null,
                    );

                    writeLog(
                      LogLevel.info,
                      "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 수신 데이터($recvData) CRC16 검증 오류",
                    );
                  } else if (rxBuffer[0] == Constants.STX &&
                      rxBuffer[1] == txBuffer[1] &&
                      rxBuffer[2] == txBuffer[2] &&
                      rxBuffer[3] == 'q'.codeUnitAt(0) &&
                      rxBuffer[5] == Constants.ETX) {
                    commResults[lastCommSeq] = CommRslt(
                      isCommSuccess: true,
                      commRecvData: recvData,
                      commErrMessage:
                          "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) 데이터 수신 완료",
                      commErrException: null,
                    );

                    writeLog(
                      LogLevel.info,
                      "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 수신:$recvData",
                    );
                  } else {
                    commResults[lastCommSeq] = CommRslt(
                      isCommSuccess: false,
                      commRecvData: recvData,
                      commErrMessage:
                          "PI_ID($piId 통신포트(${serialPort.name}) 명령어($cmd) 정의되지 않은 수신",
                      commErrException: null,
                    );

                    writeLog(
                      LogLevel.error,
                      "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 정의되지 않은 수신:$recvData",
                    );
                  }
                  break;
                } else {
                  continue;
                }
              } else {
                throw Exception("수신이 정의되지 않은 통신 명령어($cmd) 입니다:$txBuffer}");
              }
            }
          } else {
            // 타임아웃 체크
            if (DateTime.now().difference(startTime).inMilliseconds > timeoutMillis) {
              final List<int> recvData = rxBuffer.sublist(0, rxCount);

              commResults[lastCommSeq] = CommRslt(
                isCommSuccess: false,
                commRecvData: recvData,
                commErrMessage:
                    "PI_ID($piId 통신포트(${serialPort.name}) 명령어($cmd) 수신 TIMEOUT",
                commErrException: null,
              );

              writeLog(
                LogLevel.error,
                "PI_ID($piId) 통신포트(${serialPort.name}) 명령어($cmd) ${lastCommSeq + 1}번째 수신 TIMEOUT:$recvData",
              );
              break;
            } else {
              continue;
            }
          }
        }

        // 통신이 성공한 경우 재시도 루프 종료
        if (commResults[lastCommSeq]!.isCommSuccess) {
          break;
        }
      }

      // 마지막 통신 결과 리턴
      return commResults[lastCommSeq]!;
    } catch (ex) {
      // 로그 이벤트 발생
      writeLog(LogLevel.fatal, "PI ${serialPort.name} 통신 오류 : ${ex.toString()}");

      // 통신 실패 리턴
      return CommRslt(
        isCommSuccess: false,
        commRecvData: [],
        commErrMessage: "PI ${serialPort.name} 통신 오류",
        commErrException: ex is Exception ? ex : Exception(ex.toString()),
      );
    }
  }
}
