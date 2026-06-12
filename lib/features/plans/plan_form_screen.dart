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
import 'models/plan_model.dart';
import 'providers/plan_provider.dart';
import 'services/plan_service.dart';

class PlanFormScreen extends ConsumerStatefulWidget {
  final String? planId;
  const PlanFormScreen({super.key, this.planId});

  @override
  ConsumerState<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends ConsumerState<PlanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _goalCtrl = TextEditingController();
  final _milestoneCtrl = TextEditingController();

  String? _selectedYouthId;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));
  final List<Milestone> _milestones = [];
  bool _saving = false;

  PlanModel? get _existingPlan {
    if (widget.planId == null) return null;
    final plans = ref.read(planNotifierProvider);
    try {
      return (plans ?? []).firstWhere((p) => p.id == widget.planId);
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = _existingPlan;
      if (p != null) {
        _titleCtrl.text = p.title;
        _goalCtrl.text = p.goal;
        _selectedYouthId = p.youthId;
        _startDate = p.startDate;
        _endDate = p.endDate;
        _milestones.addAll(p.milestones);
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _goalCtrl.dispose();
    _milestoneCtrl.dispose();
    super.dispose();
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
      final PlanModel plan;
      if (widget.planId == null) {
        plan = await PlanService.create(
          youthId: _selectedYouthId!,
          title: _titleCtrl.text.trim(),
          goal: _goalCtrl.text.trim(),
          milestones: _milestones,
          startDate: _startDate,
          endDate: _endDate,
        );
        ref.read(planNotifierProvider.notifier).addFromServer(plan);
      } else {
        plan = await PlanService.update(
          widget.planId!,
          title: _titleCtrl.text.trim(),
          goal: _goalCtrl.text.trim(),
          milestones: _milestones,
          startDate: _startDate,
          endDate: _endDate,
        );
        ref.read(planNotifierProvider.notifier).replaceFromServer(plan);
      }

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

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2028),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => isStart ? _startDate = picked : _endDate = picked);
    }
  }

  void _addMilestone() {
    final text = _milestoneCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _milestones.add(Milestone(
        id: 'ms${DateTime.now().millisecondsSinceEpoch}',
        title: text,
        isDone: false,
      ));
      _milestoneCtrl.clear();
    });
  }

  String _fmt(DateTime d) =>
      '${d.day}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  @override
  Widget build(BuildContext context) {
    final youths = ref.watch(youthNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: const BackButton(),
        title: Text(widget.planId == null ? 'Yangi reja' : 'Rejani tahrirlash'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Card(
                child: Column(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Yosh',
                            style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: _selectedYouthId,
                          hint: Text('Yoshni tanlang',
                              style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: AppColors.textSecondary)),
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    const BorderSide(color: AppColors.border)),
                            enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    const BorderSide(color: AppColors.border)),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                    color: AppColors.primary, width: 2)),
                            filled: true,
                            fillColor: AppColors.surface,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 14),
                          ),
                          items: youths
                              .map((y) => DropdownMenuItem(
                                    value: y.id,
                                    child: Text(y.fullName,
                                        style:
                                            GoogleFonts.inter(fontSize: 14)),
                                  ))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedYouthId = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Sarlavha',
                      hint: 'Reja nomi',
                      controller: _titleCtrl,
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'Sarlavha kiritilishi shart'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Maqsad',
                      hint: 'Reja maqsadini yozing',
                      controller: _goalCtrl,
                      maxLines: 3,
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'Maqsad kiritilishi shart'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _DatePicker(
                            label: 'Boshlanish',
                            value: _fmt(_startDate),
                            onTap: () => _pickDate(true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DatePicker(
                            label: 'Tugash',
                            value: _fmt(_endDate),
                            onTap: () => _pickDate(false),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bosqichlar',
                        style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 12),
                    ..._milestones.asMap().entries.map((e) => _MilestoneTile(
                          milestone: e.value,
                          onRemove: () =>
                              setState(() => _milestones.removeAt(e.key)),
                        )),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _milestoneCtrl,
                            style: GoogleFonts.inter(fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Bosqich qo\'shing',
                              hintStyle: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: AppColors.textSecondary),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                      color: AppColors.border)),
                              enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                      color: AppColors.border)),
                              focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                      color: AppColors.primary, width: 2)),
                              filled: true,
                              fillColor: AppColors.surface,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: _addMilestone,
                          icon: const Icon(Icons.add_circle,
                              color: AppColors.primary, size: 28),
                        ),
                      ],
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

class _DatePicker extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;
  const _DatePicker(
      {required this.label, required this.value, required this.onTap});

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
                const Icon(Icons.calendar_today_outlined,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Text(value,
                    style: GoogleFonts.inter(
                        fontSize: 14, color: AppColors.textPrimary)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MilestoneTile extends StatelessWidget {
  final Milestone milestone;
  final VoidCallback onRemove;
  const _MilestoneTile({required this.milestone, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.drag_handle, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(
              child: Text(milestone.title,
                  style: GoogleFonts.inter(fontSize: 13))),
          GestureDetector(
            onTap: onRemove,
            child:
                const Icon(Icons.close, size: 16, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)
        ],
      ),
      child: child,
    );
  }
}
