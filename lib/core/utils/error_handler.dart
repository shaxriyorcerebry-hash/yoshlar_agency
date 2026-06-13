import 'package:dio/dio.dart';

String getErrorMessage(DioException error) {
  final data = error.response?.data;
  String? code;

  if (data is Map) {
    // Yangi format: { "error": { "code": "..." } }
    final errorObj = data['error'];
    if (errorObj is Map) {
      code = errorObj['code']?.toString();
    }
    // Eski format: { "detail": "..." }
    code ??= data['detail']?.toString();
  }

  return switch (code) {
    'invalid_credentials' => 'Email yoki parol noto\'g\'ri',
    'invalid_current_password' => 'Joriy parol noto\'g\'ri',
    'token_expired' || 'wrong_token_type' => 'Sessiya muddati tugadi',
    'token_invalid' || 'missing_token' => 'Token yaroqsiz',
    'role_not_allowed' => 'Ruxsat yo\'q',
    'youth_not_assigned' => 'Bu yosh sizga biriktirilmagan',
    'youth_not_found' => 'Yosh topilmadi',
    'plan_not_found' => 'Reja topilmadi',
    'meeting_not_found' => 'Uchrashuv topilmadi',
    'masul_record_not_found' => 'Profil topilmadi',
    'meeting_same_day_collision' => 'Bu kunda allaqachon uchrashuv mavjud',
    _ => 'Xato yuz berdi',
  };
}

class AppError {
  final String message;
  final int? statusCode;

  const AppError({required this.message, this.statusCode});

  @override
  String toString() => message;
}

AppError handleError(Object e) {
  if (e is DioException) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return const AppError(message: 'Ulanish vaqti tugadi');
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        if (code == 401) return const AppError(message: 'Ruxsat yo\'q', statusCode: 401);
        final msg = getErrorMessage(e);
        return AppError(message: msg, statusCode: code);
      default:
        return const AppError(message: 'Tarmoq xatosi');
    }
  }
  return AppError(message: e.toString());
}
