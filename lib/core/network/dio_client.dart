import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'secure_storage.dart';

class DioClient {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://agency.gennis.uz',
      headers: {'Content-Type': 'application/json'},
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  static void init() {
    dio.interceptors.clear();

    // Debug logging — barcha request/response/error console da ko'rinadi
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestHeader: true,
          requestBody: true,
          responseHeader: false,
          responseBody: true,
          error: true,
          logPrint: (o) => debugPrint('[DIO] $o'),
        ),
      );
    }

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorage.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            final refreshed = await _tryRefresh();
            if (refreshed) {
              final newToken = await SecureStorage.getAccessToken();
              error.requestOptions.headers['Authorization'] =
                  'Bearer $newToken';
              try {
                final response = await dio.fetch(error.requestOptions);
                return handler.resolve(response);
              } catch (e) {
                return handler.next(error);
              }
            } else {
              await SecureStorage.clearTokens();
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  static Future<bool> _tryRefresh() async {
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
}
