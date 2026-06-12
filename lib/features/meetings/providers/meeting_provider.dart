import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/meeting_model.dart';
import '../services/meeting_service.dart';

// MeetingListScreen uchun
final meetingListProvider =
    FutureProvider.autoDispose<List<MeetingModel>>((ref) async {
  return MeetingService.getList(limit: 200);
});

// YouthDetailScreen → Meetings tab uchun
final meetingsByYouthProvider =
    FutureProvider.autoDispose.family<List<MeetingModel>, String>(
  (ref, youthId) async {
    return MeetingService.getList(youthId: youthId);
  },
);

// Dashboard stats va sync operatsiyalar uchun
class MeetingNotifier extends StateNotifier<List<MeetingModel>> {
  MeetingNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    try {
      final meetings = await MeetingService.getList(limit: 1000);
      if (mounted) state = meetings;
    } catch (_) {}
  }

  Future<void> refresh() => _load();

  void addFromServer(MeetingModel meeting) {
    if (!state.any((m) => m.id == meeting.id)) {
      state = [...state, meeting];
    }
  }

  void replaceFromServer(MeetingModel meeting) {
    if (state.any((m) => m.id == meeting.id)) {
      state = state.map((m) => m.id == meeting.id ? meeting : m).toList();
    } else {
      state = [...state, meeting];
    }
  }

  Future<void> updateAttendance(
    String id, {
    required AttendanceStatus status,
    required String notes,
    String? attachmentName,
    DateTime? rescheduledTo,
  }) async {
    // Optimistik yangilanish
    state = state.map((m) {
      if (m.id == id) {
        return m.copyWith(
          attendanceStatus: status,
          notes: notes,
          attachmentName: attachmentName,
          rescheduledTo: rescheduledTo,
        );
      }
      return m;
    }).toList();
  }
}

final meetingNotifierProvider =
    StateNotifierProvider<MeetingNotifier, List<MeetingModel>>(
  (_) => MeetingNotifier(),
);
