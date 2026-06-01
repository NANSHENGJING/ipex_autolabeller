import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptedPreferences {
  static const _storage = FlutterSecureStorage(
    wOptions: WindowsOptions(useBackwardCompatibility: false),
  );

  static Future<void> setEncryptedString(String key, String value) async {
    if (value.isEmpty) {
      await remove(key);
      return;
    }
    await _storage.write(key: key, value: value);
  }

  static Future<String?> getDecryptedString(String key) async {
    return await _storage.read(key: key);
  }

  static Future<void> setEncryptedInt(String key, int value) async {
    await _storage.write(key: key, value: value.toString());
  }

  static Future<int?> getDecryptedInt(String key) async {
    final value = await _storage.read(key: key);
    if (value == null) return null;
    return int.tryParse(value);
  }

  static Future<void> setEncryptedBool(String key, bool value) async {
    await _storage.write(key: key, value: value.toString());
  }

  static Future<bool?> getDecryptedBool(String key) async {
    final value = await _storage.read(key: key);
    if (value == null) return null;
    return value.toLowerCase() == 'true';
  }

  static Future<void> setEncryptedDouble(String key, double value) async {
    await _storage.write(key: key, value: value.toString());
  }

  static Future<double?> getDecryptedDouble(String key) async {
    final value = await _storage.read(key: key);
    if (value == null) return null;
    return double.tryParse(value);
  }

  static Future<void> setEncryptedStringList(String key, List<String> value) async {
    await _storage.write(key: key, value: value.join(','));
  }

  static Future<List<String>?> getDecryptedStringList(String key) async {
    final value = await _storage.read(key: key);
    if (value == null) return null;
    return value.split(',');
  }

  static Future<void> remove(String key) async {
    await _storage.delete(key: key);
  }
}
