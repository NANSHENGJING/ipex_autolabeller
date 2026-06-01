class CnetBuildHelper {
  /// Hex 문자열 포맷팅
  static String formatHex(int value, int length) {
    return value.toRadixString(16).toUpperCase().padLeft(length, '0');
  }

  /// 개별 읽기 (rSS)
  /// [station] 국번 (예: 0, 1)
  /// [variables] 변수명 리스트 (예: ["%MW100", "%MW101"])
  static String buildRss(int station, List<String> variables) {
    String stationHex = formatHex(station, 2);
    String blockHex = formatHex(variables.length, 2);

    String payload = "${stationHex}rSS$blockHex";
    for (String v in variables) {
      String varLenHex = formatHex(v.length, 2);
      payload += "$varLenHex$v";
    }

    return payload;
  }

  /// 연속 읽기 (rSB)
  /// [station] 국번
  /// [variable] 시작 변수명
  /// [count] 연속 읽을 개수
  static String buildRsb(int station, String variable, int count) {
    String stationHex = formatHex(station, 2);
    String varLenHex = formatHex(variable.length, 2);
    String countHex = formatHex(count, 2);

    return "${stationHex}rSB$varLenHex$variable$countHex";
  }

  /// 개별 쓰기 (wSS)
  /// [station] 국번
  /// [variables] 변수명 리스트
  /// [dataHexes] 쓸 데이터 배열 (Hex, 예: ["1234", "5678"])
  static String buildWss(
    int station,
    List<String> variables,
    List<String> dataHexes,
  ) {
    String stationHex = formatHex(station, 2);
    String blockHex = formatHex(variables.length, 2);

    String payload = "${stationHex}wSS$blockHex";
    for (int i = 0; i < variables.length; i++) {
      String v = variables[i];
      String d = (i < dataHexes.length) ? dataHexes[i] : "";
      String varLenHex = formatHex(v.length, 2);
      payload += "$varLenHex$v$d";
    }

    return payload;
  }

  /// 연속 쓰기 (wSB)
  /// [station] 국번
  /// [variable] 시작 변수명
  /// [count] 연속 쓸 개수
  /// [dataHex] 쓸 데이터 전체 (Hex, 예: "12345678")
  static String buildWsb(
    int station,
    String variable,
    int count,
    String dataHex,
  ) {
    String stationHex = formatHex(station, 2);
    String varLenHex = formatHex(variable.length, 2);
    String countHex = formatHex(count, 2);

    return "${stationHex}wSB$varLenHex$variable$countHex$dataHex";
  }
}
