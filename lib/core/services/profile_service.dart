import '../network/dio_client.dart';

class SessionModel {
  final String id;
  final String ip;
  final String userAgent;
  final DateTime createdAt;
  final DateTime lastActiveAt;
  final bool isCurrent;

  const SessionModel({
    required this.id,
    required this.ip,
    required this.userAgent,
    required this.createdAt,
    required this.lastActiveAt,
    required this.isCurrent,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      id: json['id'] as String,
      ip: (json['ip'] as String?) ?? '',
      userAgent: (json['userAgent'] as String?) ?? '',
      createdAt: _parse(json['createdAt'] as String?),
      lastActiveAt: _parse(json['lastActiveAt'] as String?),
      isCurrent: (json['isCurrent'] as bool?) ?? false,
    );
  }

  static DateTime _parse(String? s) {
    if (s == null) return DateTime.now();
    try {
      return DateTime.parse(s).toLocal();
    } catch (_) {
      return DateTime.now();
    }
  }
}

class NotificationSettings {
  final bool emailEnabled;
  final bool smsEnabled;
  final bool pushEnabled;
  final bool youthUpdates;
  final bool planReminders;
  final bool meetingReminders;
  final bool dailyReport;
  final bool weeklyReport;

  const NotificationSettings({
    this.emailEnabled = true,
    this.smsEnabled = false,
    this.pushEnabled = true,
    this.youthUpdates = true,
    this.planReminders = true,
    this.meetingReminders = true,
    this.dailyReport = true,
    this.weeklyReport = false,
  });

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      emailEnabled: (json['emailEnabled'] as bool?) ?? true,
      smsEnabled: (json['smsEnabled'] as bool?) ?? false,
      pushEnabled: (json['pushEnabled'] as bool?) ?? true,
      youthUpdates: (json['youthUpdates'] as bool?) ?? true,
      planReminders: (json['planReminders'] as bool?) ?? true,
      meetingReminders: (json['meetingReminders'] as bool?) ?? true,
      dailyReport: (json['dailyReport'] as bool?) ?? true,
      weeklyReport: (json['weeklyReport'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'emailEnabled': emailEnabled,
        'smsEnabled': smsEnabled,
        'pushEnabled': pushEnabled,
        'youthUpdates': youthUpdates,
        'planReminders': planReminders,
        'meetingReminders': meetingReminders,
        'dailyReport': dailyReport,
        'weeklyReport': weeklyReport,
      };

  NotificationSettings copyWith({
    bool? emailEnabled,
    bool? smsEnabled,
    bool? pushEnabled,
    bool? youthUpdates,
    bool? planReminders,
    bool? meetingReminders,
    bool? dailyReport,
    bool? weeklyReport,
  }) {
    return NotificationSettings(
      emailEnabled: emailEnabled ?? this.emailEnabled,
      smsEnabled: smsEnabled ?? this.smsEnabled,
      pushEnabled: pushEnabled ?? this.pushEnabled,
      youthUpdates: youthUpdates ?? this.youthUpdates,
      planReminders: planReminders ?? this.planReminders,
      meetingReminders: meetingReminders ?? this.meetingReminders,
      dailyReport: dailyReport ?? this.dailyReport,
      weeklyReport: weeklyReport ?? this.weeklyReport,
    );
  }
}

class ProfileService {
  static Future<Map<String, dynamic>> getProfile() async {
    final res = await DioClient.dio.get('/api/profile');
    return res.data as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? phone,
    String? email,
    String? avatarUrl,
  }) async {
    final data = <String, dynamic>{};
    if (fullName != null) data['fullName'] = fullName;
    if (phone != null) data['phone'] = phone;
    if (email != null) data['email'] = email;
    if (avatarUrl != null) data['avatarUrl'] = avatarUrl;
    final res = await DioClient.dio.patch('/api/profile', data: data);
    return res.data as Map<String, dynamic>;
  }

  static Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await DioClient.dio.post('/api/profile/change-password', data: {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
  }

  static Future<Map<String, dynamic>> getPreferences() async {
    final res = await DioClient.dio.get('/api/profile/preferences');
    return res.data as Map<String, dynamic>;
  }

  static Future<void> updatePreferences({String? theme, String? language}) async {
    final data = <String, dynamic>{};
    if (theme != null) data['theme'] = theme;
    if (language != null) data['language'] = language;
    await DioClient.dio.put('/api/profile/preferences', data: data);
  }

  static Future<NotificationSettings> getNotifications() async {
    final res = await DioClient.dio.get('/api/profile/notifications');
    return NotificationSettings.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<NotificationSettings> updateNotifications(
      NotificationSettings settings) async {
    final res = await DioClient.dio.put(
      '/api/profile/notifications',
      data: settings.toJson(),
    );
    return NotificationSettings.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<List<SessionModel>> getSessions() async {
    final res = await DioClient.dio.get('/api/profile/sessions');
    return (res.data as List)
        .map((e) => SessionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> deleteSession(String sessionId) async {
    await DioClient.dio.delete('/api/profile/sessions/$sessionId');
  }

  static Future<int> deleteAllSessions() async {
    final res = await DioClient.dio.delete('/api/profile/sessions');
    return (res.data as Map<String, dynamic>)['revoked'] as int? ?? 0;
  }
}
