import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/error_handler.dart';
import '../../shared/widgets/status_badge.dart';
import 'models/plan_model.dart';
import 'providers/plan_provider.dart';

class PlanDetailScreen extends ConsumerWidget {
  final String planId;
  const PlanDetailScreen({super.key, required this.planId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(planNotifierProvider);
    final plan = (plans ?? []).firstWhere(
      (p) => p.id == planId,
      orElse: () => throw Exception('Plan not found'),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: const BackButton(),
        title: const Text('Reja tafsilotlari'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/home/plans/$planId/edit'),
            tooltip: 'Tahrirlash',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Asosiy ma'lumot
            _InfoCard(plan: plan),
            const SizedBox(height: 16),

            // Progress
            _ProgressCard(plan: plan),
            const SizedBox(height: 16),

            // Milestones
            _MilestonesCard(plan: plan),
            const SizedBox(height: 24),

            // Status o'zgartirish
            _StatusActions(plan: plan),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final PlanModel plan;
  const _InfoCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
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
          Row(
            children: [
              Expanded(
                child: Text(plan.title,
                    style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface)),
              ),
              StatusBadge.plan(plan.status),
            ],
          ),
          if (plan.youthName.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.person_outline,
                    size: 14, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Text(plan.youthName,
                    style: GoogleFonts.inter(
                        fontSize: 13, color: scheme.onSurfaceVariant)),
              ],
            ),
          ],
          if (plan.goal.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Maqsad',
                style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant)),
            const SizedBox(height: 4),
            Text(plan.goal,
                style: GoogleFonts.inter(
                    fontSize: 14, color: scheme.onSurface)),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              _DateChip(
                icon: Icons.play_arrow_outlined,
                label: _fmt(plan.startDate),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              _DateChip(
                icon: Icons.flag_outlined,
                label: _fmt(plan.endDate),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
}

class _DateChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _DateChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.navActiveBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(label,
              style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final PlanModel plan;
  const _ProgressCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Bajarilish',
                  style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface)),
              Text('${plan.progress}%',
                  style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: plan.progress / 100,
              minHeight: 10,
              backgroundColor: Theme.of(context).dividerColor,
              valueColor:
                  const AlwaysStoppedAnimation(AppColors.primary),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${plan.doneMilestones}/${plan.milestones.length} bosqich bajarildi',
            style: GoogleFonts.inter(
                fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _MilestonesCard extends ConsumerWidget {
  final PlanModel plan;
  const _MilestonesCard({required this.plan});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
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
          Text('Bosqichlar',
              style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface)),
          const SizedBox(height: 12),
          if (plan.milestones.isEmpty)
            Text('Bosqichlar yo\'q',
                style: GoogleFonts.inter(
                    fontSize: 14, color: scheme.onSurfaceVariant))
          else
            ...plan.milestones.map((m) => _MilestoneTile(
                  milestone: m,
                  onToggle: () => _toggle(ref, plan, m),
                )),
        ],
      ),
    );
  }

  Future<void> _toggle(WidgetRef ref, PlanModel plan, Milestone m) async {
    try {
      await ref
          .read(planNotifierProvider.notifier)
          .toggleMilestone(plan.id, m.id);
    } on DioException catch (e) {
      // Xato bo'lsa notifier qaytaradi
      debugPrint('[PlanDetail] milestone toggle error: ${getErrorMessage(e)}');
    }
  }
}

class _MilestoneTile extends StatelessWidget {
  final Milestone milestone;
  final VoidCallback onToggle;
  const _MilestoneTile({required this.milestone, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: milestone.isDone
                    ? AppColors.success
                    : Colors.transparent,
                border: Border.all(
                  color: milestone.isDone
                      ? AppColors.success
                      : scheme.onSurfaceVariant,
                  width: 2,
                ),
              ),
              child: milestone.isDone
                  ? const Icon(Icons.check, size: 13, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                milestone.title,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: milestone.isDone
                      ? scheme.onSurfaceVariant
                      : scheme.onSurface,
                  decoration: milestone.isDone
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusActions extends ConsumerStatefulWidget {
  final PlanModel plan;
  const _StatusActions({required this.plan});

  @override
  ConsumerState<_StatusActions> createState() => _StatusActionsState();
}

class _StatusActionsState extends ConsumerState<_StatusActions> {
  bool _updating = false;

  Future<void> _setStatus(PlanStatus status) async {
    setState(() => _updating = true);
    try {
      await ref
          .read(planNotifierProvider.notifier)
          .updatePlan(widget.plan.id, status: status);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status: ${status.label}'),
            backgroundColor: AppColors.success,
          ),
        );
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
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = (ref.watch(planNotifierProvider) ?? [])
        .firstWhere((p) => p.id == widget.plan.id, orElse: () => widget.plan);

    final actions = PlanStatus.values
        .where((s) => s != plan.status)
        .toList();

    if (actions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Status o\'zgartirish',
            style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: actions.map((s) {
            return OutlinedButton(
              onPressed: _updating ? null : () => _setStatus(s),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.border),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: _updating
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppColors.primary),
                    )
                  : Text(s.label,
                      style: GoogleFonts.inter(
                          fontSize: 13, color: AppColors.textPrimary)),
            );
          }).toList(),
        ),
      ],
    );
  }
}
