class TextUtil {
  static String capitalize(String text) {
    if (text.isEmpty) {
      return text;
    }
    return text[0].toUpperCase() + text.substring(1);
  }

  static String toHex(int value) {
    return '0x${value.toRadixString(16)}';
  }

  static String toPadded(int value, [int width = 3]) {
    return value.toString().padLeft(width, '0');
  }

  static String toPaddedHex(int value, [int width = 3]) {
    return '0x${value.toRadixString(16).padLeft(width, '0')}';
  }

  static String toPaddedBinary(int value, [int width = 8]) {
    return value.toRadixString(2).padLeft(width, '0');
  }

  static String toPaddedOctal(int value, [int width = 3]) {
    return value.toRadixString(8).padLeft(width, '0');
  }

  static String toPaddedHexWithPrefix(int value, [int width = 3]) {
    return '0x${value.toRadixString(16).padLeft(width, '0')}';
  }

  static String toPaddedBinaryWithPrefix(int value, [int width = 8]) {
    return '0b${value.toRadixString(2).padLeft(width, '0')}';
  }

  static String toPaddedOctalWithPrefix(int value, [int width = 3]) {
    return '0o${value.toRadixString(8).padLeft(width, '0')}';
  }

  static String toDateStr(String date) {
    if (date.trim().isEmpty) {
      return date;
    }
    return '${date.substring(0, 4)}-${date.substring(4, 6)}-${date.substring(6, 8)}';
  }

  static String dateToDateStr(DateTime date) {
    String dateStr = '';
    dateStr =
        "${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}";
    return dateStr;
  }
}

extension IntToString on int {
  String toHex() => '0x${toRadixString(16)}';
  String toPadded([int width = 3]) => toString().padLeft(width, '0');
  String toPaddedHex([int width = 3]) => '0x${toRadixString(16).padLeft(width, '0')}';
  String toPaddedBinary([int width = 8]) => toRadixString(2).padLeft(width, '0');
  String toPaddedOctal([int width = 3]) => toRadixString(8).padLeft(width, '0');
  String toPaddedHexWithPrefix([int width = 3]) =>
      '0x${toRadixString(16).padLeft(width, '0')}';
  String toPaddedBinaryWithPrefix([int width = 8]) =>
      '0b${toRadixString(2).padLeft(width, '0')}';
  String toPaddedOctalWithPrefix([int width = 3]) =>
      '0o${toRadixString(8).padLeft(width, '0')}';
}
