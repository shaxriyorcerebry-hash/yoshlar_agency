import '../../../core/network/dio_client.dart';
import '../models/meeting_model.dart';

class MeetingService {
  static Future<List<MeetingModel>> getList({
    String? youthId,
    int page = 1,
    int limit = 100,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit.clamp(1, 100),
      if (youthId != null) 'youthId': youthId,
    };
    final res = await DioClient.dio.get(
      '/api/mobile/masullar/me/meetings',
      queryParameters: params,
    );
    final data = res.data as Map<String, dynamic>;
    return (data['data'] as List? ?? [])
        .map((e) => MeetingModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<List<MeetingModel>> getAll({String? youthId}) async {
    // 1-sahifa + total ni birgalikda olish
    final params = <String, dynamic>{
      'page': 1,
      'limit': 100,
      if (youthId != null) 'youthId': youthId,
    };
    final res = await DioClient.dio.get(
      '/api/mobile/masullar/me/meetings',
      queryParameters: params,
    );
    final data = res.data as Map<String, dynamic>;
    final total = (data['total'] as num?)?.toInt() ?? 0;
    final first = (data['data'] as List? ?? [])
        .map((e) => MeetingModel.fromJson(e as Map<String, dynamic>))
        .toList();

    // 100 dan kam bo'lsa yoki hammasi kelgan bo'lsa — qaytaramiz
    if (first.length < 100 || first.length >= total) return first;

    // Qolgan sahifalarni parallel yuklash
    final remainingPages = ((total - first.length) / 100).ceil();
    final futures = List.generate(
      remainingPages,
      (i) => getList(youthId: youthId, page: i + 2, limit: 100),
    );
    final results = await Future.wait(futures);
    return [...first, ...results.expand((r) => r)];
  }

  static Future<List<MeetingModel>> getUpcoming({int days = 7}) async {
    final res = await DioClient.dio.get(
      '/api/mobile/masullar/me/meetings/upcoming',
      queryParameters: {'days': days},
    );
    return (res.data as List? ?? [])
        .map((e) => MeetingModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<MeetingModel> getById(String id) async {
    final res = await DioClient.dio.get('/api/mobile/masullar/me/meetings/$id');
    return MeetingModel.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<MeetingModel> create({
    required String youthId,
    required DateTime scheduledAt,
    required String location,
    String? agenda,
    String? type,
  }) async {
    final res = await DioClient.dio.post('/api/mobile/masullar/me/meetings', data: {
      'youthId': youthId,
      'scheduledAt': scheduledAt.toUtc().toIso8601String(),
      'location': location,
      if (agenda != null && agenda.isNotEmpty) 'agenda': agenda,
      if (type != null) 'type': type,
    });
    return MeetingModel.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<MeetingModel> update(
    String id, {
    DateTime? scheduledAt,
    String? location,
    String? agenda,
    String? type,
  }) async {
    final data = <String, dynamic>{};
    if (scheduledAt != null) {
      data['scheduledAt'] = scheduledAt.toUtc().toIso8601String();
    }
    if (location != null) data['location'] = location;
    if (agenda != null) data['agenda'] = agenda;
    if (type != null) data['type'] = type;

    final res = await DioClient.dio.patch(
      '/api/mobile/masullar/me/meetings/$id',
      data: data,
    );
    return MeetingModel.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<MeetingModel> markAttendance(
    String meetingId, {
    required AttendanceStatus attendanceStatus,
    String? notes,
  }) async {
    final res = await DioClient.dio.patch(
      '/api/mobile/masullar/me/meetings/$meetingId/attendance',
      data: {
        'attendanceStatus': attendanceStatus.apiValue,
        if (notes != null && notes.isNotEmpty) 'attendanceNotes': notes,
      },
    );
    return MeetingModel.fromJson(res.data as Map<String, dynamic>);
  }
}
