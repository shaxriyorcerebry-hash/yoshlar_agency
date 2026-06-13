import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/error_handler.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_text_field.dart';
import 'models/meeting_model.dart';
import 'providers/meeting_provider.dart';
import 'services/meeting_service.dart';

class MeetingAttendanceScreen extends ConsumerStatefulWidget {
  final String meetingId;
  const MeetingAttendanceScreen(
      {super.key, required this.meetingId});

  @override
  ConsumerState<MeetingAttendanceScreen> createState() =>
      _MeetingAttendanceScreenState();
}

class _MeetingAttendanceScreenState
    extends ConsumerState<MeetingAttendanceScreen> {
  AttendanceStatus? _status;
  final _notesCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_status == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Holat tanlang')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final updated = await MeetingService.markAttendance(
        widget.meetingId,
        attendanceStatus: _status!,
        notes: _notesCtrl.text,
      );

      final allMeetings = ref.read(meetingNotifierProvider).valueOrNull ?? [];
      final existing = allMeetings.firstWhere(
        (m) => m.id == widget.meetingId,
        orElse: () => updated,
      );
      ref.read(meetingNotifierProvider.notifier).replaceFromServer(
            updated.copyWith(youthName: existing.youthName),
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Davomat muvaffaqiyatli saqlandi'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      }
    } on DioException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(getErrorMessage(e)),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _fmtDate(DateTime d) =>
      '${d.day}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  @override
  Widget build(BuildContext context) {
    final meetingsAsync = ref.watch(meetingNotifierProvider);
    final meetings = meetingsAsync.valueOrNull ?? [];
    final meetingIdx = meetings.indexWhere((m) => m.id == widget.meetingId);

    if (meetingIdx < 0) {
      if (meetingsAsync.isLoading) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }
      return Scaffold(
        appBar: AppBar(
          leading: const BackButton(),
          title: const Text('Davomat belgilash'),
        ),
        body: const Center(child: Text('Uchrashuv topilmadi')),
      );
    }
    final meeting = meetings[meetingIdx];

    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        leading: const BackButton(),
        title: const Text('Davomat belgilash'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Tahrirlash',
            onPressed: () =>
                context.push('/home/meetings/${widget.meetingId}/edit'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
                      blurRadius: 8)
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(meeting.youthName,
                      style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface)),
                  const SizedBox(height: 6),
                  _InfoRow(
                      icon: Icons.location_on_outlined,
                      text: meeting.location),
                  const SizedBox(height: 4),
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    text:
                        '${_fmtDate(meeting.scheduledAt)}  ${meeting.scheduledAt.hour}:${meeting.scheduledAt.minute.toString().padLeft(2, '0')}',
                  ),
                  if (meeting.agenda.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    _InfoRow(
                        icon: Icons.notes_outlined, text: meeting.agenda),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
                      blurRadius: 8)
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Holat',
                      style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface)),
                  const SizedBox(height: 8),
                  ...AttendanceStatus.values.map((s) => RadioListTile<AttendanceStatus>(
                        value: s,
                        groupValue: _status,
                        activeColor: AppColors.primary,
                        contentPadding: EdgeInsets.zero,
                        title: Text(s.label,
                            style: GoogleFonts.inter(
                                fontSize: 14,
                                color: scheme.onSurface)),
                        onChanged: (v) => setState(() => _status = v),
                      )),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
                      blurRadius: 8)
                ],
              ),
              child: AppTextField(
                label: 'Izohlar',
                hint: 'Uchrashuv haqida izoh yozing...',
                controller: _notesCtrl,
                maxLines: 4,
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
                label: 'Saqlash', isLoading: _saving, onPressed: _save),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 13, color: scheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text,
              style: GoogleFonts.inter(
                  fontSize: 12, color: scheme.onSurfaceVariant)),
        ),
      ],
    );
  }
}
