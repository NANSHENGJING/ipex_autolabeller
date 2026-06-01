import 'dart:convert';

dynamic findFirstMatchingValue(String jsonString, String keyString) {
  try {
    final decoded = jsonDecode(jsonString);
    return _findFirstMatchingValueRecursive(decoded, keyString);
  } catch (e) {
    print('JSON 파싱 오류: $e');
    return null;
  }
}

dynamic _findFirstMatchingValueRecursive(dynamic current, String keyString) {
  if (current is Map<String, dynamic>) {
    for (final entry in current.entries) {
      if (entry.key == keyString && entry.value is List && entry.value.isNotEmpty) {
        return entry.value[0];
      }

      final result = _findFirstMatchingValueRecursive(entry.value, keyString);
      if (result != null) return result;
    }
  } else if (current is List) {
    for (final element in current) {
      final result = _findFirstMatchingValueRecursive(element, keyString);
      if (result != null) return result;
    }
  }

  return null;
}
