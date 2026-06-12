import 'package:dio/dio.dart';
import '../network/dio_client.dart';
import '../network/secure_storage.dart';
import '../../features/auth/auth_provider.dart';

class AuthService {
  /// App start: token bo'lsa /api/auth/me ni chaqiradi.
  /// 200 → user qaytaradi, boshqa holatda null.
  static Future<UserModel?> tryRestoreSession() async {
    final token = await SecureStorage.getAccessToken();
    if (token == null) return null;
    try {
      final res = await DioClient.dio.get('/api/auth/me');
      return _userFromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await SecureStorage.clearTokens();
      }
      return null;
    }
  }

  /// Login: tokenlarni saqlaydi, user qaytaradi.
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
    return _userFromJson(data['user'] as Map<String, dynamic>);
  }

  /// Logout: server sessiyasini o'chiradi va tokenlarni tozalaydi.
  static Future<void> logout() async {
    try {
      await DioClient.dio.post('/api/auth/logout');
    } catch (_) {}
    await SecureStorage.clearTokens();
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
