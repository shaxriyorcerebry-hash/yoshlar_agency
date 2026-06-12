import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../features/youth/models/youth_model.dart';
import '../../features/plans/models/plan_model.dart';
import '../../features/meetings/models/meeting_model.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color? textColor;
  final bool outlined;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.textColor,
    this.outlined = false,
  });

  factory StatusBadge.youth(YouthStatus status) {
    return switch (status) {
      YouthStatus.active => StatusBadge(
          label: status.label,
          color: AppColors.primary,
          textColor: Colors.white,
        ),
      YouthStatus.graduated => StatusBadge(
          label: status.label,
          color: AppColors.primary,
          outlined: true,
        ),
      YouthStatus.removed => StatusBadge(
          label: status.label,
          color: AppColors.error,
          textColor: Colors.white,
        ),
    };
  }

  factory StatusBadge.plan(PlanStatus status) {
    final (color, text) = switch (status) {
      PlanStatus.draft => (AppColors.textSecondary, Colors.white),
      PlanStatus.inProgress => (AppColors.primary, Colors.white),
      PlanStatus.completed => (AppColors.success, Colors.white),
      PlanStatus.cancelled => (AppColors.error, Colors.white),
    };
    return StatusBadge(label: status.label, color: color, textColor: text);
  }

  factory StatusBadge.meeting(AttendanceStatus status) {
    final (color, text) = switch (status) {
      AttendanceStatus.scheduled => (AppColors.textSecondary, Colors.white),
      AttendanceStatus.attended => (AppColors.success, Colors.white),
      AttendanceStatus.noShow => (AppColors.error, Colors.white),
      AttendanceStatus.rescheduled => (const Color(0xFFF59E0B), Colors.white),
    };
    return StatusBadge(label: status.label, color: color, textColor: text);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: outlined ? color.withValues(alpha: 0.08) : color,
        borderRadius: BorderRadius.circular(20),
        border: outlined ? Border.all(color: color.withValues(alpha: 0.5)) : null,
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: outlined ? color : (textColor ?? Colors.white),
        ),
      ),
    );
  }
}
