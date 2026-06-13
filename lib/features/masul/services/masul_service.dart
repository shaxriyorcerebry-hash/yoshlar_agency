import 'dart:io';
import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../models/masul_model.dart';

class MasulService {
  static Future<MasulProfile> getProfile() async {
    final res = await DioClient.dio.get('/api/mobile/masullar/me');
    return MasulProfile.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<MasulStats> getStats() async {
    final res = await DioClient.dio.get('/api/mobile/masullar/me/stats');
    return MasulStats.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<String?> uploadAvatar(File imageFile) async {
    final ext = imageFile.path.split('.').last.toLowerCase();
    final mime = ext == 'png' ? 'png' : 'jpeg';

    final formData = FormData.fromMap({
      'avatar': await MultipartFile.fromFile(
        imageFile.path,
        filename: 'avatar.$ext',
        contentType: DioMediaType('image', mime),
      ),
    });

    final res = await DioClient.dio.patch(
      '/api/mobile/masullar/me/avatar',
      data: formData,
    );

    final data = res.data as Map<String, dynamic>?;
    return data?['avatarUrl'] as String?;
  }
}
