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

class MeetingEditScreen extends ConsumerStatefulWidget {
  final String meetingId;
  const MeetingEditScreen({super.key, required this.meetingId});

  @override
  ConsumerState<MeetingEditScreen> createState() => _MeetingEditScreenState();
}

class _MeetingEditScreenState extends ConsumerState<MeetingEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationCtrl = TextEditingController();
  final _agendaCtrl = TextEditingController();

  late DateTime _date;
  late TimeOfDay _time;
  bool _saving = false;
  bool _initialized = false;

  MeetingModel? get _meeting {
    final meetings = ref.read(meetingNotifierProvider);
    try {
      return meetings.firstWhere((m) => m.id == widget.meetingId);
    } catch (_) {
      return null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final m = _meeting;
      if (m != null) {
        _locationCtrl.text = m.location;
        _agendaCtrl.text = m.agenda;
        _date = m.scheduledAt;
        _time = TimeOfDay.fromDateTime(m.scheduledAt);
      } else {
        _date = DateTime.now().add(const Duration(days: 1));
        _time = const TimeOfDay(hour: 10, minute: 0);
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _locationCtrl.dispose();
    _agendaCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime(2028),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final scheduledAt = DateTime(
        _date.year, _date.month, _date.day,
        _time.hour, _time.minute,
      );

      final updated = await MeetingService.update(
        widget.meetingId,
        scheduledAt: scheduledAt,
        location: _locationCtrl.text.trim(),
        agenda: _agendaCtrl.text.trim(),
      );

      final currentMeeting = _meeting;
      ref.read(meetingNotifierProvider.notifier).replaceFromServer(
            updated.copyWith(youthName: currentMeeting?.youthName ?? ''),
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Uchrashuv muvaffaqiyatli yangilandi'),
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
  String _fmtTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: const BackButton(),
        title: const Text('Uchrashuv tahrirlash'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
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
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _PickerField(
                            label: 'Sana',
                            value: _fmtDate(_date),
                            icon: Icons.calendar_today_outlined,
                            onTap: _pickDate,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _PickerField(
                            label: 'Vaqt',
                            value: _fmtTime(_time),
                            icon: Icons.access_time_outlined,
                            onTap: _pickTime,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Joylashuv',
                      hint: 'Uchrashuv joyi',
                      controller: _locationCtrl,
                      prefixIcon: Icons.location_on_outlined,
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'Joylashuv kiritilishi shart'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Kun tartibi',
                      hint: 'Uchrashuv maqsadini yozing',
                      controller: _agendaCtrl,
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                  label: 'Saqlash', isLoading: _saving, onPressed: _save),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerField extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  const _PickerField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary)),
        const SizedBox(height: 6),
        GestureDetector(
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
                  child: Text(value,
                      style: GoogleFonts.inter(
                          fontSize: 14, color: AppColors.textPrimary)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
