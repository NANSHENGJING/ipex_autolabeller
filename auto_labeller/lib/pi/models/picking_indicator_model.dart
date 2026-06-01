/// PI 데이터 모델 및 Enum 정의
library;

/// 통신 결과 클래스
class CommRslt {
  final bool isCommSuccess;
  final List<int> commRecvData;
  final String commErrMessage;
  final Exception? commErrException;

  String get commErrorMessage {
    if (commErrMessage.isEmpty) {
      return isCommSuccess ? "" : "정의되지 않은 통신 오류";
    } else {
      return commErrMessage;
    }
  }

  CommRslt({
    required this.isCommSuccess,
    required this.commRecvData,
    required this.commErrMessage,
    this.commErrException,
  });

  @override
  String toString() {
    return 'CommRslt(success: $isCommSuccess, msg: $commErrMessage, data: $commRecvData)';
  }
}

/// 로그 레벨
enum LogLevel {
  /// 치명적인 오류 로그
  fatal(0),

  /// 오류 로그
  error(1),

  /// 경고 로그
  warn(2),

  /// 정보 로그
  info(3);

  final int value;
  const LogLevel(this.value);

  @override
  String toString() => name.toUpperCase();
}

/// PI 버튼 유형
enum PiButtonType {
  redOn(0), // 적색 점등
  redFlash(1), // 적색 점멸
  greenOn(2), // 녹색 점등
  greenFlash(3), // 녹색 점멸
  none(4); // 소등

  final int value;
  const PiButtonType(this.value);
}

/// PI 명령어
enum PiCommand {
  f(70), // 작업지시 표시, 수량 수정 불가
  v(86), // 작업지시 표시, 결품처리 가능
  s(83), // 재고수량 표시, 과부족처리 가능
  wUpper(87), // 작업지시 표시, 완료작업 가능
  wLower(119), // 작업지시 표시, 표시전용
  x(88), // 작업지시 표시, 센서타입
  q(81), // 상태 확인 'Q'
  r(82), // 데이터 요청 'R'
  e(69); // 소등 'E'

  final int value;
  const PiCommand(this.value);

  int toByte() => value;

  @override
  String toString() {
    return String.fromCharCode(value);
  }

  static PiCommand? fromValue(int value) {
    for (var command in PiCommand.values) {
      if (command.value == value) {
        return command;
      }
    }
    return null;
  }
}

/// PI 응답 상태
class PickingIndicatorStatus {
  final bool isEnd;
  final bool isFull;
  final bool isSensorDetection;
  final String data;

  PickingIndicatorStatus({
    this.isEnd = false,
    this.isFull = false,
    this.isSensorDetection = false,
    this.data = '',
  });

  @override
  String toString() {
    return 'PickingIndicatorStatus(isEnd: $isEnd, isFull: $isFull, isSensorDetection: $isSensorDetection, data: "$data")';
  }
}
