import 'package:encrypt/encrypt.dart';
import 'dart:convert';

class AESEncryptionService {
  final String key;
  final String iv;

  AESEncryptionService(this.key, this.iv);

  String encrypt(String plainText) {
    final key = Key.fromBase64(this.key);
    final iv = IV.fromBase64(this.iv);

    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    final encrypted = encrypter.encrypt(plainText, iv: iv);

    return encrypted.base64;
  }

  String decrypt(String encryptedText) {
    final key = Key.fromUtf8(this.key);
    final iv = IV.fromUtf8(this.iv);

    final encrypter = Encrypter(AES(key, mode: AESMode.cbc));
    final decrypted = encrypter.decrypt64(encryptedText, iv: iv);

    return decrypted;
  }
}
