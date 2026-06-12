enum PlanStatus { draft, inProgress, completed, cancelled }

extension PlanStatusExt on PlanStatus {
  String get label {
    switch (this) {
      case PlanStatus.draft:
        return 'Qoralama';
      case PlanStatus.inProgress:
        return 'Jarayonda';
      case PlanStatus.completed:
        return 'Bajarildi';
      case PlanStatus.cancelled:
        return 'Bekor qilindi';
    }
  }

  String get apiValue {
    switch (this) {
      case PlanStatus.draft:
        return 'draft';
      case PlanStatus.inProgress:
        return 'in_progress';
      case PlanStatus.completed:
        return 'completed';
      case PlanStatus.cancelled:
        return 'cancelled';
    }
  }

  static PlanStatus fromApi(String s) {
    switch (s) {
      case 'draft':
        return PlanStatus.draft;
      case 'in_progress':
        return PlanStatus.inProgress;
      case 'completed':
        return PlanStatus.completed;
      case 'cancelled':
        return PlanStatus.cancelled;
      default:
        return PlanStatus.draft;
    }
  }
}

class Milestone {
  final String id;
  final String title;
  final bool isDone;

  const Milestone({
    required this.id,
    required this.title,
    required this.isDone,
  });

  factory Milestone.fromJson(Map<String, dynamic> json, {required int index}) {
    return Milestone(
      id: (json['id'] as String?) ?? 'ms_$index',
      title: (json['title'] as String?) ?? '',
      isDone: (json['done'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'done': isDone,
      };

  Milestone copyWith({bool? isDone}) =>
      Milestone(id: id, title: title, isDone: isDone ?? this.isDone);
}

class PlanModel {
  final String id;
  final String youthId;
  final String youthName;
  final String title;
  final String goal;
  final PlanStatus status;
  final int progress;
  final DateTime startDate;
  final DateTime endDate;
  final List<Milestone> milestones;

  const PlanModel({
    required this.id,
    required this.youthId,
    required this.youthName,
    required this.title,
    required this.goal,
    required this.status,
    required this.progress,
    required this.startDate,
    required this.endDate,
    required this.milestones,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    final milestoneList = (json['milestones'] as List?) ?? [];
    return PlanModel(
      id: json['id'] as String,
      youthId: (json['youthId'] as String?) ?? '',
      youthName: (json['youthName'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      goal: (json['goal'] as String?) ?? '',
      status: PlanStatusExt.fromApi(json['status'] as String? ?? ''),
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      startDate: _parseDate(json['startDate'] as String?),
      endDate: _parseDate(json['endDate'] as String?),
      milestones: milestoneList
          .asMap()
          .entries
          .map((e) => Milestone.fromJson(
                e.value as Map<String, dynamic>,
                index: e.key,
              ))
          .toList(),
    );
  }

  static DateTime _parseDate(String? s) {
    if (s == null || s.isEmpty) return DateTime.now();
    try {
      return DateTime.parse(s);
    } catch (_) {
      return DateTime.now();
    }
  }

  PlanModel copyWith({
    String? youthName,
    String? title,
    String? goal,
    PlanStatus? status,
    int? progress,
    DateTime? startDate,
    DateTime? endDate,
    List<Milestone>? milestones,
  }) {
    return PlanModel(
      id: id,
      youthId: youthId,
      youthName: youthName ?? this.youthName,
      title: title ?? this.title,
      goal: goal ?? this.goal,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      milestones: milestones ?? this.milestones,
    );
  }

  int get doneMilestones => milestones.where((m) => m.isDone).length;
}
