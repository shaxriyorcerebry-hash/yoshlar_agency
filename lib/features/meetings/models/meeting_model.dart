enum AttendanceStatus { scheduled, attended, noShow, rescheduled }

extension AttendanceStatusExt on AttendanceStatus {
  String get label {
    switch (this) {
      case AttendanceStatus.scheduled:
        return 'Rejalashtirilgan';
      case AttendanceStatus.attended:
        return 'Qatnashdi';
      case AttendanceStatus.noShow:
        return 'Kelmadi';
      case AttendanceStatus.rescheduled:
        return 'Qayta rejalashtirildi';
    }
  }

  String get apiValue {
    switch (this) {
      case AttendanceStatus.scheduled:
        return 'scheduled';
      case AttendanceStatus.attended:
        return 'attended';
      case AttendanceStatus.noShow:
        return 'no_show';
      case AttendanceStatus.rescheduled:
        return 'rescheduled';
    }
  }

  static AttendanceStatus fromApi(String s) {
    switch (s) {
      case 'scheduled':
        return AttendanceStatus.scheduled;
      case 'attended':
        return AttendanceStatus.attended;
      case 'no_show':
        return AttendanceStatus.noShow;
      case 'rescheduled':
        return AttendanceStatus.rescheduled;
      default:
        return AttendanceStatus.scheduled;
    }
  }
}

class MeetingAttachment {
  final String filename;
  final String path;
  final int size;
  final String contentType;

  const MeetingAttachment({
    required this.filename,
    required this.path,
    required this.size,
    required this.contentType,
  });

  factory MeetingAttachment.fromJson(Map<String, dynamic> json) {
    return MeetingAttachment(
      filename: (json['filename'] as String?) ?? '',
      path: (json['path'] as String?) ?? '',
      size: (json['size'] as num?)?.toInt() ?? 0,
      contentType: (json['contentType'] as String?) ?? '',
    );
  }
}

class MeetingModel {
  final String id;
  final String youthId;
  final String youthName;
  final DateTime scheduledAt;
  final String type;
  final String location;
  final String agenda;
  final AttendanceStatus attendanceStatus;
  final String notes;
  final String? attachmentName;
  final DateTime? rescheduledTo;
  final List<MeetingAttachment> attachments;

  const MeetingModel({
    required this.id,
    required this.youthId,
    required this.youthName,
    required this.scheduledAt,
    required this.type,
    required this.location,
    required this.agenda,
    required this.attendanceStatus,
    required this.notes,
    this.attachmentName,
    this.rescheduledTo,
    this.attachments = const [],
  });

  factory MeetingModel.fromJson(Map<String, dynamic> json) {
    final attachmentsList = (json['attachments'] as List?) ?? [];
    return MeetingModel(
      id: json['id'] as String,
      youthId: (json['youthId'] as String?) ?? '',
      youthName: (json['youthName'] as String?) ?? '',
      scheduledAt: _parseDateTime(json['scheduledAt'] as String?),
      type: (json['type'] as String?) ?? 'individual',
      location: (json['location'] as String?) ?? '',
      agenda: (json['agenda'] as String?) ?? '',
      attendanceStatus:
          AttendanceStatusExt.fromApi(json['attendanceStatus'] as String? ?? 'scheduled'),
      notes: (json['attendanceNotes'] as String?) ?? '',
      rescheduledTo: json['rescheduledAt'] != null
          ? DateTime.tryParse(json['rescheduledAt'] as String)
          : null,
      attachments: attachmentsList
          .map((e) => MeetingAttachment.fromJson(e as Map<String, dynamic>))
          .toList(),
      attachmentName: attachmentsList.isNotEmpty
          ? (attachmentsList.first['filename'] as String?)
          : null,
    );
  }

  static DateTime _parseDateTime(String? s) {
    if (s == null || s.isEmpty) return DateTime.now();
    try {
      return DateTime.parse(s).toLocal();
    } catch (_) {
      return DateTime.now();
    }
  }

  MeetingModel copyWith({
    String? youthName,
    DateTime? scheduledAt,
    String? type,
    String? location,
    String? agenda,
    AttendanceStatus? attendanceStatus,
    String? notes,
    String? attachmentName,
    DateTime? rescheduledTo,
    List<MeetingAttachment>? attachments,
  }) {
    return MeetingModel(
      id: id,
      youthId: youthId,
      youthName: youthName ?? this.youthName,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      type: type ?? this.type,
      location: location ?? this.location,
      agenda: agenda ?? this.agenda,
      attendanceStatus: attendanceStatus ?? this.attendanceStatus,
      notes: notes ?? this.notes,
      attachmentName: attachmentName ?? this.attachmentName,
      rescheduledTo: rescheduledTo ?? this.rescheduledTo,
      attachments: attachments ?? this.attachments,
    );
  }
}
