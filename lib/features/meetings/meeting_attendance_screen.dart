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
  DateTime? _rescheduledDate;
  TimeOfDay? _rescheduledTime;
  bool _saving = false;

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  MeetingModel? get _meeting {
    final meetings = ref.read(meetingNotifierProvider);
    try {
      return meetings.firstWhere((m) => m.id == widget.meetingId);
    } catch (_) {
      return null;
    }
  }

  Future<void> _save() async {
    if (_status == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Holat tanlang')),
      );
      return;
    }
    if (_status == AttendanceStatus.rescheduled &&
        (_rescheduledDate == null || _rescheduledTime == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yangi sana va vaqtni kiriting')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      String? rescheduledDateStr;
      String? rescheduledTimeStr;

      if (_status == AttendanceStatus.rescheduled &&
          _rescheduledDate != null &&
          _rescheduledTime != null) {
        rescheduledDateStr =
            '${_rescheduledDate!.year}-${_rescheduledDate!.month.toString().padLeft(2, '0')}-${_rescheduledDate!.day.toString().padLeft(2, '0')}';
        rescheduledTimeStr =
            '${_rescheduledTime!.hour.toString().padLeft(2, '0')}:${_rescheduledTime!.minute.toString().padLeft(2, '0')}';
      }

      final updated = await MeetingService.markAttendance(
        widget.meetingId,
        attendanceStatus: _status!,
        status: _status!.apiValue,
        notes: _notesCtrl.text,
        rescheduledDate: rescheduledDateStr,
        rescheduledTime: rescheduledTimeStr,
      );

      // Local state ni yangilaymiz
      final currentMeeting = _meeting;
      ref.read(meetingNotifierProvider.notifier).replaceFromServer(
            updated.copyWith(
              youthName: currentMeeting?.youthName ?? '',
            ),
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

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2028),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme:
              const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _rescheduledDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme:
              const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _rescheduledTime = picked);
  }

  String _fmtDate(DateTime d) =>
      '${d.day}.${d.month.toString().padLeft(2, '0')}.${d.year}';
  String _fmtTime(TimeOfDay t) =>
      '${t.hour}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final meeting = ref.watch(meetingNotifierProvider).firstWhere(
          (m) => m.id == widget.meetingId,
          orElse: () => _meeting!,
        );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: const BackButton(),
        title: const Text('Davomat belgilash'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Meeting ma'lumoti
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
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
                          color: AppColors.textPrimary)),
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

            // Holat tanlash
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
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
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  ...AttendanceStatus.values.map((s) => RadioListTile<AttendanceStatus>(
                        value: s,
                        groupValue: _status,
                        activeColor: AppColors.primary,
                        contentPadding: EdgeInsets.zero,
                        title: Text(s.label,
                            style: GoogleFonts.inter(
                                fontSize: 14,
                                color: AppColors.textPrimary)),
                        onChanged: (v) => setState(() => _status = v),
                      )),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Qayta rejalashtirish
            if (_status == AttendanceStatus.rescheduled) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 8)
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Yangi sana va vaqt',
                        style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _PickerButton(
                            label: _rescheduledDate != null
                                ? _fmtDate(_rescheduledDate!)
                                : 'Sana',
                            icon: Icons.calendar_today_outlined,
                            onTap: _pickDate,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _PickerButton(
                            label: _rescheduledTime != null
                                ? _fmtTime(_rescheduledTime!)
                                : 'Vaqt',
                            icon: Icons.access_time_outlined,
                            onTap: _pickTime,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Izohlar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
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
    return Row(
      children: [
        Icon(icon, size: 13, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text,
              style: GoogleFonts.inter(
                  fontSize: 12, color: AppColors.textSecondary)),
        ),
      ],
    );
  }
}

class _PickerButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _PickerButton(
      {required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(label,
                  style: GoogleFonts.inter(
                      fontSize: 13, color: AppColors.textPrimary)),
            ),
          ],
        ),
      ),
    );
  }
}
