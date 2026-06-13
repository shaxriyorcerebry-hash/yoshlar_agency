import '../../../core/network/dio_client.dart';
import '../models/youth_model.dart';

class PaginatedYouth {
  final List<YouthModel> items;
  final int total;

  const PaginatedYouth({required this.items, required this.total});
}

class YouthService {
  static Future<PaginatedYouth> getList({
    int page = 1,
    int limit = 50,
    String? status,
    String? search,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (status != null) 'status': status,
      if (search != null && search.isNotEmpty) 'search': search,
    };
    final res =
        await DioClient.dio.get('/api/mobile/masullar/me/youth', queryParameters: params);
    final data = res.data as Map<String, dynamic>;
    return PaginatedYouth(
      items: (data['data'] as List? ?? [])
          .map((e) => YouthModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (data['total'] as num?)?.toInt() ?? 0,
    );
  }

  static Future<YouthModel> getById(String id) async {
    final res = await DioClient.dio.get('/api/mobile/masullar/me/youth/$id');
    return YouthModel.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<YouthModel> update(
      String id, {
      String? contact,
      String? notes,
    }) async {
    final data = <String, dynamic>{};
    if (contact != null) data['contact'] = contact;
    if (notes != null) data['notes'] = notes;
    final res =
        await DioClient.dio.patch('/api/mobile/masullar/me/youth/$id', data: data);
    return YouthModel.fromJson(res.data as Map<String, dynamic>);
  }
}
