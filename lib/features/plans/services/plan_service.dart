import '../../../core/network/dio_client.dart';
import '../models/plan_model.dart';

class PlanService {
  static Future<List<PlanModel>> getList({
    String? youthId,
    String? status,
    int page = 1,
    int limit = 100,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (youthId != null) 'youthId': youthId,
      if (status != null) 'status': status,
    };
    final res =
        await DioClient.dio.get('/api/plans', queryParameters: params);
    final data = res.data as Map<String, dynamic>;
    return (data['data'] as List? ?? [])
        .map((e) => PlanModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<PlanModel> getById(String id) async {
    final res = await DioClient.dio.get('/api/plans/$id');
    return PlanModel.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<PlanModel> create({
    required String youthId,
    required String title,
    required String goal,
    required List<Milestone> milestones,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final res = await DioClient.dio.post('/api/plans', data: {
      'youthId': youthId,
      'title': title,
      'goal': goal,
      'milestones': milestones.map((m) => m.toJson()).toList(),
      'startDate': _fmtDate(startDate),
      'endDate': _fmtDate(endDate),
    });
    return PlanModel.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<PlanModel> update(
    String id, {
    PlanStatus? status,
    int? progress,
    List<Milestone>? milestones,
    String? title,
    String? goal,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final data = <String, dynamic>{};
    if (status != null) data['status'] = status.apiValue;
    if (progress != null) data['progress'] = progress;
    if (milestones != null) {
      data['milestones'] = milestones.map((m) => m.toJson()).toList();
    }
    if (title != null) data['title'] = title;
    if (goal != null) data['goal'] = goal;
    if (startDate != null) data['startDate'] = _fmtDate(startDate);
    if (endDate != null) data['endDate'] = _fmtDate(endDate);

    final res =
        await DioClient.dio.patch('/api/plans/$id', data: data);
    return PlanModel.fromJson(res.data as Map<String, dynamic>);
  }

  static String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
