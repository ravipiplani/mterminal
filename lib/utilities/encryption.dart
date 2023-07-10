import 'package:encrypt/encrypt.dart';

class Encryption {
  Encryption({required this.encryptionKey, required this.vector}) {
    _key = Key.fromUtf8(encryptionKey);
    _iv = IV.fromLength(16);
  }

  final String encryptionKey;
  final String vector;
  late Key _key;
  late IV _iv;

  String encryption(String plainText) {
    final encrypter = Encrypter(AES(_key, mode: AESMode.cbc));
    final encrypted = encrypter.encrypt(plainText, iv: _iv);

    return encrypted.base64;
  }

  String decryption(String plainText) {
    final encrypter = Encrypter(AES(_key, mode: AESMode.cbc));
    final decrypted = encrypter.decrypt(Encrypted.from64(plainText), iv: _iv);

    return decrypted;
  }
}
