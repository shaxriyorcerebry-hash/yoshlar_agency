import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static Future<void> saveTokens(String access, String refresh) async {
    try {
      await _storage.write(key: 'accessToken', value: access);
      await _storage.write(key: 'refreshToken', value: refresh);
    } catch (_) {}
  }

  static Future<String?> getAccessToken() async {
    try {
      return await _storage.read(key: 'accessToken');
    } catch (_) {
      return null;
    }
  }

  static Future<String?> getRefreshToken() async {
    try {
      return await _storage.read(key: 'refreshToken');
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearTokens() async {
    try {
      await _storage.delete(key: 'accessToken');
      await _storage.delete(key: 'refreshToken');
    } catch (_) {}
  }
}
