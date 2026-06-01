/// BCU 데이터 모델 및 Enum 정의
library;

/// 통신 결과 클래스
class BcuCommRslt {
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

  const BcuCommRslt({
    required this.isCommSuccess,
    required this.commRecvData,
    required this.commErrMessage,
    this.commErrException,
  });

  @override
  String toString() {
    return 'BcuCommRslt(success: $isCommSuccess, msg: $commErrMessage, data: $commRecvData)';
  }
}

/// BCU 명령어
enum BcuCommand {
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
  const BcuCommand(this.value);

  int toByte() => value;

  @override
  String toString() {
    return String.fromCharCode(value);
  }

  static BcuCommand? fromValue(int value) {
    for (var command in BcuCommand.values) {
      if (command.value == value) {
        return command;
      }
    }
    return null;
  }
}

/// BCU PI 응답 상태
class BcuStatus {
  final bool isEnd;
  final bool isFull;
  final bool isSensorDetection;
  final String data;

  BcuStatus({
    this.isEnd = false,
    this.isFull = false,
    this.isSensorDetection = false,
    this.data = '',
  });

  @override
  String toString() {
    return 'BcuStatus(isEnd: $isEnd, isFull: $isFull, isSensorDetection: $isSensorDetection, data: "$data")';
  }
}
