import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/meeting_model.dart';
import '../services/meeting_service.dart';

// Upcoming meetings (dashboard uchun)
final upcomingMeetingsProvider =
    FutureProvider.autoDispose.family<List<MeetingModel>, int>(
  (ref, days) async {
    return MeetingService.getUpcoming(days: days);
  },
);

class MeetingNotifier
    extends StateNotifier<AsyncValue<List<MeetingModel>>> {
  MeetingNotifier() : super(const AsyncLoading()) {
    _load();
  }

  Future<void> _load() async {
    state = const AsyncLoading();
    try {
      final meetings = await MeetingService.getAll();
      if (mounted) state = AsyncData(meetings);
    } catch (e, st) {
      if (mounted) state = AsyncError(e, st);
    }
  }

  Future<void> refresh() => _load();

  void addFromServer(MeetingModel meeting) {
    final current = state.valueOrNull ?? [];
    if (!current.any((m) => m.id == meeting.id)) {
      state = AsyncData([...current, meeting]);
    }
  }

  void replaceFromServer(MeetingModel meeting) {
    final current = state.valueOrNull ?? [];
    if (current.any((m) => m.id == meeting.id)) {
      state = AsyncData(
          current.map((m) => m.id == meeting.id ? meeting : m).toList());
    } else {
      state = AsyncData([...current, meeting]);
    }
  }

  Future<void> updateAttendance(
    String id, {
    required AttendanceStatus status,
    required String notes,
    String? attachmentName,
    DateTime? rescheduledTo,
  }) async {
    final current = state.valueOrNull ?? [];
    state = AsyncData(current.map((m) {
      if (m.id == id) {
        return m.copyWith(
          attendanceStatus: status,
          notes: notes,
          attachmentName: attachmentName,
          rescheduledTo: rescheduledTo,
        );
      }
      return m;
    }).toList());
  }
}

final meetingNotifierProvider = StateNotifierProvider<MeetingNotifier,
    AsyncValue<List<MeetingModel>>>(
  (_) => MeetingNotifier(),
);
