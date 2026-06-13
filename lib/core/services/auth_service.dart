import 'package:dio/dio.dart';
import '../network/dio_client.dart';
import '../network/secure_storage.dart';
import '../../features/auth/auth_provider.dart';

class AuthService {
  /// App start: 3 bosqichda sessiyani tiklaydi.
  /// 1) accessToken → /api/auth/me
  /// 2) refreshToken → yangi tokenlar → /api/auth/me
  /// 3) saqlangan email/parol → login → /api/auth/me
  /// Uchala yo'l ham ishlamasa → null (faqat bu holatda login sahifasi)
  static Future<UserModel?> tryRestoreSession() async {
    // 1-bosqich: accessToken bilan urinib ko'r
    final token = await SecureStorage.getAccessToken();
    if (token != null) {
      try {
        final res = await DioClient.dio.get('/api/auth/me');
        return _userFromJson(res.data as Map<String, dynamic>);
      } on DioException catch (e) {
        if (e.response?.statusCode != 401) return null;
        // 401 → keyingi bosqichga o'tadi
      }
    }

    // 2-bosqich: refreshToken bilan yangi token ol
    if (await _tryRefreshTokens()) {
      try {
        final res = await DioClient.dio.get('/api/auth/me');
        return _userFromJson(res.data as Map<String, dynamic>);
      } catch (_) {}
    }

    // 3-bosqich: saqlangan email/parol bilan qayta login
    final creds = await SecureStorage.getCredentials();
    if (creds != null) {
      try {
        return await login(creds.email, creds.password);
      } catch (_) {}
    }

    // Hamma yo'l tugadi — faqat shu holatda login sahifasi ko'rinadi
    await SecureStorage.clearTokens();
    return null;
  }

  static Future<bool> _tryRefreshTokens() async {
    try {
      final refresh = await SecureStorage.getRefreshToken();
      if (refresh == null) return false;
      final tempDio = Dio(
        BaseOptions(
          baseUrl: 'https://agency.gennis.uz',
          headers: {'Content-Type': 'application/json'},
        ),
      );
      final res = await tempDio.post(
        '/api/auth/refresh',
        data: {'refreshToken': refresh},
      );
      await SecureStorage.saveTokens(
        res.data['accessToken'] as String,
        res.data['refreshToken'] as String,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Login: tokenlar + credentials ni saqlaydi, user qaytaradi.
  /// Xato bo'lsa DioException tashlanadi.
  static Future<UserModel> login(String email, String password) async {
    final res = await DioClient.dio.post('/api/auth/login', data: {
      'email': email,
      'password': password,
    });
    final data = res.data as Map<String, dynamic>;
    await SecureStorage.saveTokens(
      data['accessToken'] as String,
      data['refreshToken'] as String,
    );
    await SecureStorage.saveCredentials(email, password);
    return _userFromJson(data['user'] as Map<String, dynamic>);
  }

  /// Logout: faqat user o'zi bosganida — hamma ma'lumotni tozalaydi.
  static Future<void> logout() async {
    try {
      await DioClient.dio.post('/api/auth/logout');
    } catch (_) {}
    await SecureStorage.clearAll();
  }

  static UserModel _userFromJson(Map<String, dynamic> m) => UserModel(
        id: m['id'] as String,
        fullName: m['fullName'] as String,
        email: m['email'] as String,
        phone: (m['phone'] as String?) ?? '',
        role: m['role'] as String,
        district: (m['districtId'] as String?) ?? '',
        avatarUrl: m['avatarUrl'] as String?,
      );
}
