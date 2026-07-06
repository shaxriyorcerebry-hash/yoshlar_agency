enum YouthStatus { active, graduated, removed }

extension YouthStatusExt on YouthStatus {
  String get label {
    switch (this) {
      case YouthStatus.active:
        return 'Faol';
      case YouthStatus.graduated:
        return 'Bitirgan';
      case YouthStatus.removed:
        return 'Olib tashlangan';
    }
  }

  String get apiValue {
    switch (this) {
      case YouthStatus.active:
        return 'active';
      case YouthStatus.graduated:
        return 'graduated';
      case YouthStatus.removed:
        return 'removed';
    }
  }
}

class YouthModel {
  final String id;
  final String fullName;
  final String phone;
  final String address;
  final String category;
  final YouthStatus status;
  final String district;
  final String notes;
  final DateTime? lastMeetingAt;
  final DateTime? dateOfBirth;

  const YouthModel({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.address,
    required this.category,
    required this.status,
    required this.district,
    required this.notes,
    this.lastMeetingAt,
    this.dateOfBirth,
  });

  factory YouthModel.fromJson(Map<String, dynamic> json) {
    final raw = json['lastMeetingAt'] as String?;
    final dob = json['dateOfBirth'] as String?;
    return YouthModel(
      id: json['id'] as String,
      fullName: (json['fullName'] as String?) ?? '',
      phone: (json['contact'] as String?) ?? '',
      address: (json['address'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      status: _parseStatus(json['status'] as String? ?? ''),
      district: (json['districtId'] as String?) ?? '',
      notes: (json['notes'] as String?) ?? '',
      lastMeetingAt: raw != null ? DateTime.tryParse(raw) : null,
      dateOfBirth: dob != null ? DateTime.tryParse(dob) : null,
    );
  }

  static YouthStatus _parseStatus(String s) {
    switch (s) {
      case 'active':
        return YouthStatus.active;
      case 'graduated':
        return YouthStatus.graduated;
      case 'removed':
        return YouthStatus.removed;
      default:
        return YouthStatus.active;
    }
  }

  bool get isUnseen {
    if (lastMeetingAt == null) return true;
    return lastMeetingAt!
        .isBefore(DateTime.now().subtract(const Duration(days: 7)));
  }

  YouthModel copyWith({
    String? phone,
    String? notes,
    YouthStatus? status,
  }) {
    return YouthModel(
      id: id,
      fullName: fullName,
      phone: phone ?? this.phone,
      address: address,
      category: category,
      status: status ?? this.status,
      district: district,
      notes: notes ?? this.notes,
      lastMeetingAt: lastMeetingAt,
      dateOfBirth: dateOfBirth,
    );
  }

  String get initials {
    // Ketma-ket bo'shliqlar bo'sh bo'laklar hosil qiladi — ularni tashlab yuboramiz
    final parts =
        fullName.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts.isNotEmpty ? parts[0][0].toUpperCase() : '?';
  }

  /// Kategoriya boshidagi raqam ("01. Probatsiya..." → "01"). Yo'q bo'lsa bo'sh.
  String get categoryNumber =>
      RegExp(r'^\s*(\d+)').firstMatch(category)?.group(1) ?? '';

  /// Kategoriya matni — boshidagi raqam va nuqtasiz.
  String get categoryLabel =>
      category.replaceFirst(RegExp(r'^\s*\d+\s*[.\-)]*\s*'), '').trim();
}
