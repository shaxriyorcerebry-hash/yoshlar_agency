import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ui_kit.dart';
import 'models/meeting_model.dart';
import 'providers/meeting_provider.dart';

// Uchrashuv holati → rang xaritasi (holat pill uchun)
Color _meetingStatusColor(AttendanceStatus s) => switch (s) {
      AttendanceStatus.scheduled => const Color(0xFF2563EB),
      AttendanceStatus.attended => AppColors.success,
      AttendanceStatus.noShow => AppColors.error,
      AttendanceStatus.rescheduled => AppColors.warning,
    };

// ─── Filter enum ─────────────────────────────────────────────────────────────

enum _Filter { all, attended, scheduled, noShow }

extension _FilterX on _Filter {
  String label(AppStrings l) {
    switch (this) {
      case _Filter.all:       return l.all;
      case _Filter.attended:  return l.meetingDone;
      case _Filter.scheduled: return l.meetingScheduled;
      case _Filter.noShow:    return l.meetingCancelled;
    }
  }

  Color get activeColor {
    switch (this) {
      case _Filter.all:       return const Color(0xFF1E3A5F);
      case _Filter.attended:  return const Color(0xFF16A34A);
      case _Filter.scheduled: return const Color(0xFF2563EB);
      case _Filter.noShow:    return const Color(0xFFDC2626);
    }
  }

  bool matches(AttendanceStatus s) {
    switch (this) {
      case _Filter.all:       return true;
      case _Filter.attended:  return s == AttendanceStatus.attended;
      case _Filter.scheduled: return s == AttendanceStatus.scheduled ||
                                     s == AttendanceStatus.rescheduled;
      case _Filter.noShow:    return s == AttendanceStatus.noShow;
    }
  }
}

// ─── Group key enum ───────────────────────────────────────────────────────────

enum _GroupKey { upcoming, today, yesterday, thisWeek, lastWeek, earlier }

extension _GroupKeyX on _GroupKey {
  String label(AppStrings l) {
    switch (this) {
      case _GroupKey.upcoming:  return l.upcoming;
      case _GroupKey.today:     return l.today;
      case _GroupKey.yesterday: return l.yesterday;
      case _GroupKey.thisWeek:  return l.thisWeek;
      case _GroupKey.lastWeek:  return l.lastWeek;
      case _GroupKey.earlier:   return l.earlier;
    }
  }
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class MeetingListScreen extends ConsumerStatefulWidget {
  const MeetingListScreen({super.key});

  @override
  ConsumerState<MeetingListScreen> createState() => _MeetingListScreenState();
}

class _MeetingListScreenState extends ConsumerState<MeetingListScreen> {
  _Filter _selected = _Filter.all;

  // ── Helpers ────────────────────────────────────────────────────────────────

  List<MeetingModel> _applyFilter(List<MeetingModel> all) =>
      all.where((m) => _selected.matches(m.attendanceStatus)).toList();

  int _countFor(_Filter f, List<MeetingModel> all) =>
      all.where((m) => f.matches(m.attendanceStatus)).length;

  _GroupKey _groupKeyFor(MeetingModel m) {
    final now   = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d     = DateTime(m.scheduledAt.year, m.scheduledAt.month, m.scheduledAt.day);

    if (d.isAfter(today))  return _GroupKey.upcoming;
    if (d == today)        return _GroupKey.today;

    final yesterday     = today.subtract(const Duration(days: 1));
    final weekStart     = today.subtract(Duration(days: today.weekday - 1));
    final lastWeekStart = weekStart.subtract(const Duration(days: 7));

    if (d == yesterday)             return _GroupKey.yesterday;
    if (!d.isBefore(weekStart))     return _GroupKey.thisWeek;
    if (!d.isBefore(lastWeekStart)) return _GroupKey.lastWeek;
    return _GroupKey.earlier;
  }

  // Upcoming sorted ascending, past sorted descending (most-recent first)
  Map<_GroupKey, List<MeetingModel>> _group(List<MeetingModel> meetings) {
    final now   = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final upcoming = meetings
        .where((m) {
          final d = DateTime(m.scheduledAt.year, m.scheduledAt.month, m.scheduledAt.day);
          return !d.isBefore(today);
        })
        .toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    final past = meetings
        .where((m) {
          final d = DateTime(m.scheduledAt.year, m.scheduledAt.month, m.scheduledAt.day);
          return d.isBefore(today);
        })
        .toList()
      ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));

    final result = <_GroupKey, List<MeetingModel>>{};
    for (final m in [...upcoming, ...past]) {
      result.putIfAbsent(_groupKeyFor(m), () => []).add(m);
    }
    return result;
  }

  // Flatten: header → cards → header → cards …
  List<Object> _flatItems(Map<_GroupKey, List<MeetingModel>> grouped) {
    final items = <Object>[];
    for (final entry in grouped.entries) {
      items.add(entry.key);
      items.addAll(entry.value);
    }
    return items;
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n          = ref.watch(l10nProvider);
    final meetingsAsync = ref.watch(meetingNotifierProvider);
    final allMeetings   = meetingsAsync.valueOrNull ?? [];
    final filtered      = _applyFilter(allMeetings);
    final items         = _flatItems(_group(filtered));
    final scheme        = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        titleSpacing: 16,
        toolbarHeight: 64,
        title: Row(
          children: [
            Text(
              l10n.navMeetings,
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(width: 10),
            CountPill(count: allMeetings.length, unit: l10n.countUnit),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.go('/home/meetings/new'),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Filtr pill'lari ───────────────────────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: Row(
              children: _Filter.values.map((f) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterPill(
                    label: f.label(l10n),
                    count: _countFor(f, allMeetings),
                    selected: _selected == f,
                    color: f.activeColor,
                    onTap: () => setState(() => _selected = f),
                  ),
                );
              }).toList(),
            ),
          ),

          // ── Grouped list ──────────────────────────────────────────────────
          Expanded(
            child: meetingsAsync.isLoading && allMeetings.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.event_busy_outlined,
                              size: 52,
                              color: scheme.onSurfaceVariant
                                  .withValues(alpha: 0.35),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.noMeetings,
                              style: GoogleFonts.inter(
                                color: scheme.onSurfaceVariant,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: () =>
                            ref.read(meetingNotifierProvider.notifier).refresh(),
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: items.length,
                          itemBuilder: (_, i) {
                            final item = items[i];
                            if (item is _GroupKey) {
                              return _GroupHeader(title: item.label(l10n));
                            }
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _MeetingCard(
                                meeting: item as MeetingModel,
                                l10n: l10n,
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

// ─── Group header ─────────────────────────────────────────────────────────────

class _GroupHeader extends StatelessWidget {
  final String title;
  const _GroupHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 8),
      child: Row(
        children: [
          Text(
            title.toUpperCase(),
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Divider(
              thickness: 1,
              color: Theme.of(context).dividerColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Meeting card ─────────────────────────────────────────────────────────────

class _MeetingCard extends StatelessWidget {
  final MeetingModel meeting;
  final AppStrings l10n;
  const _MeetingCard({required this.meeting, required this.l10n});

  String _fmt(DateTime d) =>
      '${d.day}.${d.month.toString().padLeft(2, '0')}.${d.year}  '
      '${d.hour}:${d.minute.toString().padLeft(2, '0')}';

  String _typeLabel(String type) => switch (type) {
        'individual' => 'Individual (1:1)',
        'group'      => 'Guruh',
        'online'     => 'Online',
        'phone'      => 'Telefon',
        _            => type,
      };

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
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Theme.of(context).dividerColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InitialsAvatar(
                    initials: initialsOf(meeting.youthName), size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          meeting.youthName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _typeLabel(meeting.type),
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusPill(
                  label: meeting.attendanceStatus.label,
                  color: _meetingStatusColor(meeting.attendanceStatus),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : const Color(0xFFF6F8F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _Row(
                    icon: Icons.calendar_today_outlined,
                    text: _fmt(meeting.scheduledAt),
                  ),
                  if (meeting.location.isNotEmpty) ...[
                    const SizedBox(height: 7),
                    _Row(
                        icon: Icons.location_on_outlined,
                        text: meeting.location),
                  ],
                  if (meeting.agenda.isNotEmpty) ...[
                    const SizedBox(height: 7),
                    _Row(icon: Icons.notes_outlined, text: meeting.agenda),
                  ],
                ],
              ),
            ),
            if (meeting.rescheduledTo != null) ...[
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFFF59E0B).withValues(alpha: 0.12)
                      : const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFFF59E0B)
                        .withValues(alpha: isDark ? 0.3 : 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.schedule,
                        size: 13, color: Color(0xFFF59E0B)),
                    const SizedBox(width: 4),
                    Text(
                      '${l10n.rescheduledTo} ${_fmt(meeting.rescheduledTo!)}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: isDark
                            ? const Color(0xFFF59E0B)
                            : const Color(0xFFB45309),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Row helper ───────────────────────────────────────────────────────────────

class _Row extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Row({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.inter(fontSize: 12, color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
