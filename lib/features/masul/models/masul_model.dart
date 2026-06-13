class MasulProfile {
  final String id;
  final String fullName;
  final String districtId;
  final String? organizationId;
  final String? phone;
  final String? email;
  final String? position;
  final int youthCount;
  final String createdAt;

  const MasulProfile({
    required this.id,
    required this.fullName,
    required this.districtId,
    this.organizationId,
    this.phone,
    this.email,
    this.position,
    required this.youthCount,
    required this.createdAt,
  });

  factory MasulProfile.fromJson(Map<String, dynamic> json) {
    return MasulProfile(
      id: (json['id'] as String?) ?? '',
      fullName: (json['fullName'] as String?) ?? '',
      districtId: (json['districtId'] as String?) ?? '',
      organizationId: json['organizationId'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      position: json['position'] as String?,
      youthCount: (json['youthCount'] as num?)?.toInt() ?? 0,
      createdAt: (json['createdAt'] as String?) ?? '',
    );
  }
}

class MasulStats {
  final int totalYouth;
  final int active;
  final int graduated;
  final int removed;
  final int plansActive;
  final int meetingsUpcoming;

  const MasulStats({
    required this.totalYouth,
    required this.active,
    required this.graduated,
    required this.removed,
    required this.plansActive,
    required this.meetingsUpcoming,
  });

  factory MasulStats.fromJson(Map<String, dynamic> json) {
    return MasulStats(
      totalYouth: (json['totalYouth'] as num?)?.toInt() ?? 0,
      active: (json['active'] as num?)?.toInt() ?? 0,
      graduated: (json['graduated'] as num?)?.toInt() ?? 0,
      removed: (json['removed'] as num?)?.toInt() ?? 0,
      plansActive: (json['plansActive'] as num?)?.toInt() ?? 0,
      meetingsUpcoming: (json['meetingsUpcoming'] as num?)?.toInt() ?? 0,
    );
  }

  static const empty = MasulStats(
    totalYouth: 0,
    active: 0,
    graduated: 0,
    removed: 0,
    plansActive: 0,
    meetingsUpcoming: 0,
  );
}
