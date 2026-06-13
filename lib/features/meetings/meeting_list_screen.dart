import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/status_badge.dart';
import 'models/meeting_model.dart';
import 'providers/meeting_provider.dart';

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

  IconData get icon {
    switch (this) {
      case _Filter.all:       return Icons.calendar_month_outlined;
      case _Filter.attended:  return Icons.check_circle_outline;
      case _Filter.scheduled: return Icons.access_time_outlined;
      case _Filter.noShow:    return Icons.cancel_outlined;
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
        title: Text(l10n.navMeetings),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.go('/home/meetings/new'),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Filter cards ──────────────────────────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: _Filter.values.map((f) {
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: _FilterCard(
                    filter: f,
                    count: _countFor(f, allMeetings),
                    isSelected: _selected == f,
                    l10n: l10n,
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

// ─── Filter card ─────────────────────────────────────────────────────────────

class _FilterCard extends StatelessWidget {
  final _Filter filter;
  final int count;
  final bool isSelected;
  final AppStrings l10n;
  final VoidCallback onTap;

  const _FilterCard({
    required this.filter,
    required this.count,
    required this.isSelected,
    required this.l10n,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color  = filter.activeColor;

    final bg = isSelected
        ? (isDark
            ? color.withValues(alpha: 0.32)
            : color.withValues(alpha: 0.10))
        : scheme.surface;

    final borderColor = isSelected
        ? color.withValues(alpha: isDark ? 0.90 : 0.60)
        : Theme.of(context).dividerColor;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 148,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? color.withValues(alpha: isDark ? 0.35 : 0.18)
                  : Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
              blurRadius: isSelected ? 14 : 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    filter.label(l10n),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? color : scheme.onSurfaceVariant,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$count',
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? color : scheme.onSurface,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              filter.icon,
              size: 20,
              color: isSelected ? color : scheme.onSurfaceVariant,
            ),
          ],
        ),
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
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).dividerColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    meeting.youthName,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                StatusBadge.meeting(meeting.attendanceStatus),
              ],
            ),
            const SizedBox(height: 8),
            _Row(
              icon: Icons.calendar_today_outlined,
              text: _fmt(meeting.scheduledAt),
            ),
            const SizedBox(height: 4),
            _Row(
              icon: Icons.category_outlined,
              text: _typeLabel(meeting.type),
            ),
            const SizedBox(height: 4),
            _Row(icon: Icons.location_on_outlined, text: meeting.location),
            if (meeting.agenda.isNotEmpty) ...[
              const SizedBox(height: 4),
              _Row(icon: Icons.notes_outlined, text: meeting.agenda),
            ],
            if (meeting.rescheduledTo != null) ...[
              const SizedBox(height: 6),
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
