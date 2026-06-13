import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/error_handler.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_text_field.dart';
import '../youth/providers/youth_provider.dart';
import 'providers/meeting_provider.dart';
import 'services/meeting_service.dart';

const _meetingTypes = [
  ('individual', 'Individual (1:1)'),
  ('group', 'Guruh'),
  ('online', 'Online'),
  ('phone', 'Telefon'),
];

class MeetingFormScreen extends ConsumerStatefulWidget {
  const MeetingFormScreen({super.key});

  @override
  ConsumerState<MeetingFormScreen> createState() => _MeetingFormScreenState();
}

class _MeetingFormScreenState extends ConsumerState<MeetingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationCtrl = TextEditingController();
  final _agendaCtrl = TextEditingController();

  String? _selectedYouthId;
  String _selectedType = 'individual';
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 10, minute: 0);
  bool _saving = false;

  @override
  void dispose() {
    _locationCtrl.dispose();
    _agendaCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime(2028),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: isDark
              ? const ColorScheme.dark(primary: AppColors.primary)
              : const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: isDark
              ? const ColorScheme.dark(primary: AppColors.primary)
              : const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedYouthId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yoshni tanlang')),
      );
      return;
    }
    setState(() => _saving = true);

    try {
      final scheduledAt = DateTime(
        _date.year, _date.month, _date.day,
        _time.hour, _time.minute,
      );

      final meeting = await MeetingService.create(
        youthId: _selectedYouthId!,
        scheduledAt: scheduledAt,
        location: _locationCtrl.text.trim(),
        agenda: _agendaCtrl.text.trim(),
        type: _selectedType,
      );

      final youths = ref.read(youthNotifierProvider).valueOrNull ?? [];
      final youthName = youths
          .where((y) => y.id == _selectedYouthId)
          .map((y) => y.fullName)
          .firstOrNull ?? '';

      ref.read(meetingNotifierProvider.notifier).addFromServer(
            meeting.copyWith(youthName: youthName),
          );

      if (mounted) context.pop();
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
      '${t.hour}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final youths = ref.watch(youthNotifierProvider).valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Yangi uchrashuv'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _Card(
                child: Column(
                  children: [
                    _DropdownField<String>(
                      label: 'Yosh',
                      hint: 'Yoshni tanlang',
                      value: _selectedYouthId,
                      items: youths
                          .map((y) => DropdownMenuItem(
                                value: y.id,
                                child: Text(y.fullName,
                                    style: GoogleFonts.inter(fontSize: 14)),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedYouthId = v),
                    ),
                    const SizedBox(height: 14),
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
                    _DropdownField<String>(
                      label: 'Uchrashuv turi',
                      hint: 'Turni tanlang',
                      value: _selectedType,
                      items: _meetingTypes
                          .map((t) => DropdownMenuItem(
                                value: t.$1,
                                child: Text(t.$2,
                                    style: GoogleFonts.inter(fontSize: 14)),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedType = v);
                      },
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
              AppButton(label: 'Saqlash', isLoading: _saving, onPressed: _save),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.06),
            blurRadius: 8,
          ),
        ],
      ),
      child: child,
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  final String label;
  final String hint;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _DropdownField({
    required this.label,
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          value: value,
          dropdownColor: cs.surface,
          hint: Text(hint,
              style: GoogleFonts.inter(
                  fontSize: 14, color: cs.onSurfaceVariant)),
          items: items,
          onChanged: onChanged,
          style: GoogleFonts.inter(fontSize: 14, color: cs.onSurface),
          decoration: InputDecoration(
            filled: true,
            fillColor: theme.inputDecorationTheme.fillColor ?? cs.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: cs.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: cs.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: cs.primary, width: 2),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          ),
        ),
      ],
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
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final fillColor = theme.inputDecorationTheme.fillColor ?? cs.surface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: cs.outline),
            ),
            child: Row(
              children: [
                Icon(icon, size: 16, color: cs.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    value,
                    style: GoogleFonts.inter(
                        fontSize: 14, color: cs.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
