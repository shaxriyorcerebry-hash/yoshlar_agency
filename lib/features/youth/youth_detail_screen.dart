import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/ui_kit.dart';
import '../meetings/providers/meeting_provider.dart';
import '../meetings/models/meeting_model.dart';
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
  // Oxirgi sinxronlangan qiymatlar — build() da keraksiz controller yangilanishini oldini oladi
  String _lastPhone = '';
  String _lastNotes = '';

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 1, vsync: this);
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

  // Faqat qiymat o'zgarganda controller ni yangilaydi — har build da emas
  void _syncControllers(YouthModel youth) {
    if (!_editing) {
      if (_lastPhone != youth.phone) {
        _lastPhone = youth.phone;
        _phoneCtrl.text = youth.phone;
      }
      if (_lastNotes != youth.notes) {
        _lastNotes = youth.notes;
        _notesCtrl.text = youth.notes;
      }
    }
  }

  void _cancelEditing(YouthModel youth) {
    // Reset kontrollerlarni server qiymatlariga qaytarish
    _lastPhone = '';
    _lastNotes = '';
    setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final youthAsync = ref.watch(youthNotifierProvider);
    final youths = youthAsync.valueOrNull ?? [];

    YouthModel? youth;
    try {
      youth = youths.firstWhere((y) => y.id == widget.youthId);
    } catch (_) {}

    if (youth == null) {
      if (youthAsync.isLoading) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
        );
      }
      return Scaffold(
        appBar: AppBar(leading: const BackButton()),
        body: const Center(child: Text('Yosh topilmadi')),
      );
    }

    _syncControllers(youth);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        leading: const BackButton(),
        title: const Text('Yoshlar ma\'lumoti'),
        actions: [
          if (_editing)
            TextButton(
              onPressed: () {
                ref.read(youthNotifierProvider.notifier).updateYouth(
                      youth!.id,
                      phone: _phoneCtrl.text,
                      notes: _notesCtrl.text,
                    );
                setState(() {
                  _editing = false;
                  _lastPhone = _phoneCtrl.text;
                  _lastNotes = _notesCtrl.text;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Saqlandi')),
                );
              },
              child: Text('Saqlash',
                  style: GoogleFonts.inter(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600)),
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
            unselectedLabelColor: scheme.onSurfaceVariant,
            indicatorColor: AppColors.primary,
            labelStyle:
                GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
            tabs: const [
              Tab(text: 'Uchrashuvlar'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _MeetingsTab(youthId: youth.id),
              ],
            ),
          ),
          if (_editing)
            _EditPanel(
              phoneCtrl: _phoneCtrl,
              notesCtrl: _notesCtrl,
              onCancel: () => _cancelEditing(youth!),
            ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends ConsumerWidget {
  final YouthModel youth;
  const _ProfileHeader({required this.youth});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: scheme.surface,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          InitialsAvatar(initials: youth.initials, size: 64),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  youth.fullName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    StatusBadge.youth(youth.status),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isDark
                              ? scheme.surfaceContainerHighest
                              : Theme.of(context).scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: Theme.of(context).dividerColor),
                        ),
                        child: Text(youth.category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                                fontSize: 11,
                                color: scheme.onSurfaceVariant)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _InfoRow(
                  icon: Icons.phone_outlined,
                  text: youth.phone.isEmpty
                      ? ref.watch(l10nProvider).noPhone
                      : youth.phone,
                  muted: youth.phone.isEmpty,
                ),
                if (youth.dateOfBirth != null)
                  _InfoRow(
                    icon: Icons.cake_outlined,
                    text:
                        '${youth.dateOfBirth!.day.toString().padLeft(2, '0')}.${youth.dateOfBirth!.month.toString().padLeft(2, '0')}.${youth.dateOfBirth!.year}',
                  ),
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
  final bool muted;
  const _InfoRow({required this.icon, required this.text, this.muted = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = muted
        ? scheme.onSurfaceVariant.withValues(alpha: 0.6)
        : scheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Expanded(
            child: Text(text,
                style: GoogleFonts.inter(
                    fontSize: 12,
                    color: color,
                    fontStyle:
                        muted ? FontStyle.italic : FontStyle.normal)),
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
    final scheme = Theme.of(context).colorScheme;
    final meetingsAsync = ref.watch(meetingNotifierProvider);
    final meetings = (meetingsAsync.valueOrNull ?? [])
        .where((m) => m.youthId == youthId)
        .toList();

    if (meetingsAsync.isLoading && meetings.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    if (meetings.isEmpty) {
      return Center(
          child: Text('Uchrashuvlar yo\'q',
              style: GoogleFonts.inter(color: scheme.onSurfaceVariant)));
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
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => context.push('/home/meetings/${meeting.id}/attendance'),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
                blurRadius: 8)
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(meeting.location,
                      style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface)),
                  const SizedBox(height: 2),
                  Text(
                    '${meeting.scheduledAt.day}.${meeting.scheduledAt.month.toString().padLeft(2, '0')}.${meeting.scheduledAt.year} ${meeting.scheduledAt.hour}:${meeting.scheduledAt.minute.toString().padLeft(2, '0')}',
                    style: GoogleFonts.inter(
                        fontSize: 12, color: scheme.onSurfaceVariant),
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
    final scheme = Theme.of(context).colorScheme;

    return Container(
      color: scheme.surface,
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(
              label: 'Telefon',
              controller: phoneCtrl,
              prefixIcon: Icons.phone_outlined),
          const SizedBox(height: 12),
          AppTextField(label: 'Izohlar', controller: notesCtrl, maxLines: 3),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: AppButton(
                      label: 'Bekor', isOutlined: true, onPressed: onCancel)),
            ],
          ),
        ],
      ),
    );
  }
}
