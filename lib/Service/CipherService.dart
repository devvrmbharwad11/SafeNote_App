import 'dart:convert';

class CipherService {
  final String _salt = 'secure_vault_salt_2025';

  String encryptText(String plainText, String pin) {
    if (plainText.isEmpty) return '';
    return base64Encode(utf8.encode(plainText));
  }

  String decryptText(String cipherText, String pin) {
    if (cipherText.isEmpty) return '';
    try {
      return utf8.decode(base64Decode(cipherText));
    } catch (e) {
      return 'Decryption Error';
    }
  }

  String encryptMasterPin(String pin) {
    return base64Encode(utf8.encode(pin));
  }

  String decryptMasterPin(String encryptedPin) {
    try {
      return utf8.decode(base64Decode(encryptedPin));
    } catch (e) {
      return '';
    }
  }
}