// models/searchResult.dart
class SearchResult2 {
  SearchResult2(this.details);

  factory SearchResult2.fromJson(Map<String, dynamic> json) {
    return SearchResult2(json.map((key, value) => MapEntry(key, value)));
  }

  factory SearchResult2.fromJsonTree(Map<String, Object> json) {
    return SearchResult2(json.map((key, value) => MapEntry(key, value)));
  }
  final Map<String, dynamic> details;

  // 객체를 JSON 형태로 변환하는 메서드
  Map<String, dynamic> toJson() {
    return details;
  }

  // 데이터에 접근하기 위한 메서드
  dynamic getValue(String key) {
    return details[key];
  }

  // 데이터를 추가하거나 수정하기 위한 메서드
  void setValue(String key, dynamic value) {
    details[key] = value;
  }
}
