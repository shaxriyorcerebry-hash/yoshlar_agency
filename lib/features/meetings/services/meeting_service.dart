import 'dart:io';
import 'package:dio/dio.dart';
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
      'limit': limit,
      if (youthId != null) 'youthId': youthId,
    };
    final res =
        await DioClient.dio.get('/api/meetings', queryParameters: params);
    final data = res.data as Map<String, dynamic>;
    return (data['data'] as List? ?? [])
        .map((e) => MeetingModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<MeetingModel> getById(String id) async {
    final res = await DioClient.dio.get('/api/meetings/$id');
    return MeetingModel.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<MeetingModel> create({
    required String youthId,
    required DateTime scheduledAt,
    required String location,
    String? agenda,
    String? type,
  }) async {
    final res = await DioClient.dio.post('/api/meetings', data: {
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
  }) async {
    final data = <String, dynamic>{};
    if (scheduledAt != null) {
      data['scheduledAt'] = scheduledAt.toUtc().toIso8601String();
    }
    if (location != null) data['location'] = location;
    if (agenda != null) data['agenda'] = agenda;

    final res =
        await DioClient.dio.patch('/api/meetings/$id', data: data);
    return MeetingModel.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<MeetingModel> markAttendance(
    String meetingId, {
    required AttendanceStatus attendanceStatus,
    required String status,
    String? notes,
    String? rescheduledDate,
    String? rescheduledTime,
    File? attachment,
  }) async {
    final fields = <String, dynamic>{
      'attendanceStatus': attendanceStatus.apiValue,
      'status': status,
      if (notes != null && notes.isNotEmpty) 'attendanceNotes': notes,
      if (rescheduledDate != null) 'rescheduledDate': rescheduledDate,
      if (rescheduledTime != null) 'rescheduledTime': rescheduledTime,
    };

    if (attachment != null) {
      fields['attachment'] = await MultipartFile.fromFile(
        attachment.path,
        filename: attachment.path.split(Platform.pathSeparator).last,
      );
    }

    final res = await DioClient.dio.patch(
      '/api/meetings/$meetingId/attendance',
      data: FormData.fromMap(fields),
    );
    return MeetingModel.fromJson(res.data as Map<String, dynamic>);
  }
}
