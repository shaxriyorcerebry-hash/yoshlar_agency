import 'package:dio/dio.dart';

String getErrorMessage(DioException error) {
  final detail = error.response?.data?['detail'];
  return switch (detail) {
    'invalid_credentials' => 'Email yoki parol noto\'g\'ri',
    'invalid_current_password' => 'Joriy parol noto\'g\'ri',
    'token_expired' => 'Sessiya muddati tugadi',
    'token_invalid' => 'Token yaroqsiz',
    'role_not_allowed' => 'Ruxsat yo\'q',
    'youth_not_assigned' => 'Bu yosh sizga biriktirilmagan',
    'youth_not_found' => 'Yosh topilmadi',
    'plan_not_found' => 'Reja topilmadi',
    'meeting_not_found' => 'Uchrashuv topilmadi',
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
        if (code == 404) return const AppError(message: 'Ma\'lumot topilmadi', statusCode: 404);
        return AppError(message: 'Server xatosi: $code', statusCode: code);
      default:
        return const AppError(message: 'Tarmoq xatosi');
    }
  }
  return AppError(message: e.toString());
}
