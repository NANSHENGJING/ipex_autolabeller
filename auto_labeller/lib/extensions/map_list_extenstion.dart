extension MapListExtension on Iterable<Map<String, dynamic>> {
  List<Map<String, String>> toStringMapList() {
    return map((map) {
      return map.map((key, value) => MapEntry(key, value.toString()));
    }).toList();
  }
}

extension MapListToMergedMap on Iterable<Map<String, dynamic>> {
  Map<String, String> toMergedIndexedMap(
    String listName, {
    List<String> commonKeys = const ['school', 'class'],
  }) {
    final mergedMap = <String, String>{};

    // 리스트가 비어있으면 빈 맵 반환
    if (isEmpty) {
      return mergedMap;
    }

    // 첫 번째 맵에서 공통 키들을 먼저 추가
    final firstMap = first;
    for (var key in commonKeys) {
      if (firstMap.containsKey(key)) {
        mergedMap[key] = firstMap[key].toString();
      }
    }

    // 모든 맵을 순회하며 공통 키를 제외한 나머지 키에 인덱스를 붙여 추가
    for (var i = 0; i < length; i++) {
      final currentMap = elementAt(i);
      currentMap.forEach((key, value) {
        if (!commonKeys.contains(key)) {
          mergedMap['$listName[$i].$key'] = value.toString();
        }
      });
    }

    return mergedMap;
  }
}
