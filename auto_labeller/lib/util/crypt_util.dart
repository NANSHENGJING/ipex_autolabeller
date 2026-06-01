import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

class CryptUtil {
  Uint8List crypt(bool isEncrypt, Uint8List data, Uint8List key, Uint8List iv) {
    final params = ParametersWithIV<KeyParameter>(KeyParameter(key), iv);
    final paddingParams =
        PaddedBlockCipherParameters<ParametersWithIV<KeyParameter>, Null>(params, null);
    final cipher = CBCBlockCipher(AESEngine());
    final paddingCipher = PaddedBlockCipherImpl(PKCS7Padding(), cipher)
      ..init(isEncrypt, paddingParams);
    return paddingCipher.process(data);
  }
}

// 4️⃣ SHA-256 해시 생성 함수 (단방향 해시)
Uint8List generateSHA256Hash(String data) {
  final digest = SHA256Digest();
  final input = utf8.encode(data); // 입력 데이터를 바이트로 변환
  return digest.process(Uint8List.fromList(input)); // SHA-256 해시값 반환
}

// 4️⃣ SHA-512 해시 생성 함수 (단방향 해시)
Uint8List generateSHA512Hash(String data) {
  final digest = SHA512Digest();
  final input = utf8.encode(data); // 입력 데이터를 바이트로 변환
  return digest.process(Uint8List.fromList(input)); // SHA-256 해시값 반환
}
