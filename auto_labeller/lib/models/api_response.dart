enum Status {
  LOADING,
  COMPLETED,
  ERROR,
  NO_NETWORK, // 네트워크 연결 없음 추가
}

class ApiResponse<T> {
  // 에러 메시지

  ApiResponse.loading() : status = Status.LOADING;
  ApiResponse.completed(this.data) : status = Status.COMPLETED;
  ApiResponse.error(this.message) : status = Status.ERROR;
  ApiResponse.noNetwork() : status = Status.NO_NETWORK, message = "네트워크 연결을 확인해주세요.";
  Status status;
  T? data; // 성공 시 데이터
  String? message;

  @override
  String toString() {
    return "Status : $status \n Message : $message \n Data : $data";
  }
}
