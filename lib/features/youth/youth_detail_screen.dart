import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/status_badge.dart';
import '../plans/providers/plan_provider.dart';
import '../meetings/providers/meeting_provider.dart';
import '../meetings/models/meeting_model.dart';
import '../plans/models/plan_model.dart';
import 'models/youth_model.dart';
import 'providers/youth_provider.dart';
import 'package:go_router/go_router.dart';

class YouthDetailScreen extends ConsumerStatefulWidget {
  final String youthId;
  const YouthDetailScreen({super.key, required this.youthId});

  @override
  ConsumerState<YouthDetailScreen> createState() => _YouthDetailScreenState();
}

class _YouthDetailScreenState extends ConsumerState<YouthDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  late TextEditingController _phoneCtrl;
  late TextEditingController _notesCtrl;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _phoneCtrl = TextEditingController();
    _notesCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _tab.dispose();
    _phoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final youths = ref.watch(youthNotifierProvider);
    final youth = youths.firstWhere(
      (y) => y.id == widget.youthId,
      orElse: () => throw Exception('Not found'),
    );

    if (!_editing) {
      _phoneCtrl.text = youth.phone;
      _notesCtrl.text = youth.notes;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: const BackButton(),
        title: const Text('Yoshlar ma\'lumoti'),
        actions: [
          if (_editing)
            TextButton(
              onPressed: () {
                ref.read(youthNotifierProvider.notifier).updateYouth(
                      youth.id,
                      phone: _phoneCtrl.text,
                      notes: _notesCtrl.text,
                    );
                setState(() => _editing = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Saqlandi')),
                );
              },
              child: Text('Saqlash', style: GoogleFonts.inter(color: AppColors.primary, fontWeight: FontWeight.w600)),
            )
          else
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => setState(() => _editing = true),
            ),
        ],
      ),
      body: Column(
        children: [
          _ProfileHeader(youth: youth),
          TabBar(
            controller: _tab,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
            tabs: const [
              Tab(text: 'Rejalar'),
              Tab(text: 'Uchrashuvlar'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _PlansTab(youthId: youth.id),
                _MeetingsTab(youthId: youth.id),
              ],
            ),
          ),
          if (_editing)
            _EditPanel(
              phoneCtrl: _phoneCtrl,
              notesCtrl: _notesCtrl,
              onCancel: () => setState(() => _editing = false),
            ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final YouthModel youth;
  const _ProfileHeader({required this.youth});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(color: AppColors.avatarBg, shape: BoxShape.circle),
            child: Center(
              child: Text(
                youth.initials,
                style: GoogleFonts.inter(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  youth.fullName,
                  style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    StatusBadge.youth(youth.status),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(youth.category, style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _InfoRow(icon: Icons.phone_outlined, text: youth.phone),
                _InfoRow(icon: Icons.location_on_outlined, text: youth.address),
              ],
            ),
          ),
        ],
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
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          Icon(icon, size: 13, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Expanded(
            child: Text(text, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
          ),
        ],
      ),
    );
  }
}

class _PlansTab extends ConsumerWidget {
  final String youthId;
  const _PlansTab({required this.youthId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = (ref.watch(planNotifierProvider) ?? []).where((p) => p.youthId == youthId).toList();
    if (plans.isEmpty) {
      return Center(child: Text('Rejalar yo\'q', style: GoogleFonts.inter(color: AppColors.textSecondary)));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: plans.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _MiniPlanCard(plan: plans[i]),
    );
  }
}

class _MiniPlanCard extends StatelessWidget {
  final PlanModel plan;
  const _MiniPlanCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(plan.title,
                    style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              ),
              StatusBadge.plan(plan.status),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: plan.progress / 100,
            backgroundColor: AppColors.border,
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 4),
          Text(
            '${plan.progress}% • ${plan.doneMilestones}/${plan.milestones.length} bosqich',
            style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _MeetingsTab extends ConsumerWidget {
  final String youthId;
  const _MeetingsTab({required this.youthId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meetings = ref.watch(meetingNotifierProvider).where((m) => m.youthId == youthId).toList();
    if (meetings.isEmpty) {
      return Center(child: Text('Uchrashuvlar yo\'q', style: GoogleFonts.inter(color: AppColors.textSecondary)));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: meetings.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _MiniMeetingCard(meeting: meetings[i]),
    );
  }
}

class _MiniMeetingCard extends StatelessWidget {
  final MeetingModel meeting;
  const _MiniMeetingCard({required this.meeting});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/home/meetings/${meeting.id}/attendance'),
      child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meeting.location,
                    style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text(
                  '${meeting.scheduledAt.day}.${meeting.scheduledAt.month.toString().padLeft(2, '0')}.${meeting.scheduledAt.year} ${meeting.scheduledAt.hour}:${meeting.scheduledAt.minute.toString().padLeft(2, '0')}',
                  style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          StatusBadge.meeting(meeting.attendanceStatus),
        ],
      ),
      ),
    );
  }
}

class _EditPanel extends StatelessWidget {
  final TextEditingController phoneCtrl;
  final TextEditingController notesCtrl;
  final VoidCallback onCancel;

  const _EditPanel({
    required this.phoneCtrl,
    required this.notesCtrl,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.only(
        left: 16, right: 16, top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(label: 'Telefon', controller: phoneCtrl, prefixIcon: Icons.phone_outlined),
          const SizedBox(height: 12),
          AppTextField(label: 'Izohlar', controller: notesCtrl, maxLines: 3),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: AppButton(label: 'Bekor', isOutlined: true, onPressed: onCancel)),
            ],
          ),
        ],
      ),
    );
  }
}
