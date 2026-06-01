/// 통신 결과 클래스
class CommRslt {
  /// 생성자
  CommRslt({
    required bool isCommSuccess,
    required List<int> commRecvData,
    required String commErrMessage,
    Exception? commErrException,
  }) : _isCommSuccess = isCommSuccess,
       _commRecvData = commRecvData,
       _commErrMessage = commErrMessage,
       _commErrException = commErrException;

  /// 통신 성공 여부
  final bool _isCommSuccess;

  /// 통신 수신 데이터
  final List<int> _commRecvData;

  /// 통신 오류 메시지
  final String _commErrMessage;

  /// 오류 발생 예외
  final Exception? _commErrException;

  /// 통신 성공 여부
  bool get isCommSuccess => _isCommSuccess;

  /// 통신 수신 데이터
  List<int> get commRecvData => _commRecvData;

  /// 통신 오류 메시지
  String get commErrorMessage {
    if (_commErrMessage.isEmpty) {
      return _isCommSuccess ? "" : "정의되지 않은 통신 오류";
    } else {
      return _commErrMessage;
    }
  }

  /// 통신 오류 예외
  Exception? get commErrorException => _commErrException;
}
