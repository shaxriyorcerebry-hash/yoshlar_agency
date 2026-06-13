import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static Future<void> saveTokens(String access, String refresh) async {
    try {
      await Future.wait([
        _storage.write(key: 'accessToken', value: access),
        _storage.write(key: 'refreshToken', value: refresh),
      ]);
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

  static Future<void> saveCredentials(String email, String password) async {
    try {
      await Future.wait([
        _storage.write(key: 'savedEmail', value: email),
        _storage.write(key: 'savedPassword', value: password),
      ]);
    } catch (_) {}
  }

  static Future<({String email, String password})?> getCredentials() async {
    try {
      final results = await Future.wait([
        _storage.read(key: 'savedEmail'),
        _storage.read(key: 'savedPassword'),
      ]);
      final email = results[0];
      final password = results[1];
      if (email != null && password != null) {
        return (email: email, password: password);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearTokens() async {
    try {
      await Future.wait([
        _storage.delete(key: 'accessToken'),
        _storage.delete(key: 'refreshToken'),
      ]);
    } catch (_) {}
  }

  static Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
    } catch (_) {}
  }
}
