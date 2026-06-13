import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/profile_service.dart';

final _notifProvider =
    StateNotifierProvider<_NotifNotifier, AsyncValue<NotificationSettings>>(
  (_) => _NotifNotifier(),
);

class _NotifNotifier
    extends StateNotifier<AsyncValue<NotificationSettings>> {
  _NotifNotifier() : super(const AsyncLoading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final s = await ProfileService.getNotifications();
      if (mounted) state = AsyncData(s);
    } catch (e, st) {
      if (mounted) state = AsyncError(e, st);
    }
  }

  Future<void> toggle(String key, bool value) async {
    final current = state.value;
    if (current == null) return;

    final updated = _applyKey(current, key, value);
    state = AsyncData(updated);

    try {
      final saved = await ProfileService.updateNotifications(updated);
      if (mounted) state = AsyncData(saved);
    } catch (_) {
      if (mounted) state = AsyncData(current);
    }
  }

  NotificationSettings _applyKey(
      NotificationSettings s, String key, bool v) {
    switch (key) {
      case 'emailEnabled':
        return s.copyWith(emailEnabled: v);
      case 'smsEnabled':
        return s.copyWith(smsEnabled: v);
      case 'pushEnabled':
        return s.copyWith(pushEnabled: v);
      case 'youthUpdates':
        return s.copyWith(youthUpdates: v);
      case 'planReminders':
        return s.copyWith(planReminders: v);
      case 'meetingReminders':
        return s.copyWith(meetingReminders: v);
      case 'dailyReport':
        return s.copyWith(dailyReport: v);
      case 'weeklyReport':
        return s.copyWith(weeklyReport: v);
      default:
        return s;
    }
  }
}

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_notifProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        leading: BackButton(onPressed: () => context.pop()),
        title: const Text('Bildirishnomalar'),
      ),
      body: async.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline,
                  size: 48, color: AppColors.error),
              const SizedBox(height: 12),
              Text('Yuklab bo\'lmadi',
                  style: GoogleFonts.inter(color: scheme.onSurfaceVariant)),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => ref.invalidate(_notifProvider),
                child: const Text('Qayta urinish'),
              ),
            ],
          ),
        ),
        data: (notifs) => _NotifList(notifs: notifs),
      ),
    );
  }
}

class _NotifList extends ConsumerWidget {
  final NotificationSettings notifs;
  const _NotifList({required this.notifs});

  static const _items = [
    ('Email', 'emailEnabled'),
    ('SMS', 'smsEnabled'),
    ('Push bildirishnoma', 'pushEnabled'),
    ('Yoshlar yangiliklari', 'youthUpdates'),
    ('Reja eslatmalari', 'planReminders'),
    ('Uchrashuv eslatmalari', 'meetingReminders'),
    ('Kunlik hisobot', 'dailyReport'),
    ('Haftalik hisobot', 'weeklyReport'),
  ];

  bool _getValue(String key) {
    switch (key) {
      case 'emailEnabled':
        return notifs.emailEnabled;
      case 'smsEnabled':
        return notifs.smsEnabled;
      case 'pushEnabled':
        return notifs.pushEnabled;
      case 'youthUpdates':
        return notifs.youthUpdates;
      case 'planReminders':
        return notifs.planReminders;
      case 'meetingReminders':
        return notifs.meetingReminders;
      case 'dailyReport':
        return notifs.dailyReport;
      case 'weeklyReport':
        return notifs.weeklyReport;
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
              blurRadius: 8),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: _items.map((item) {
          final (label, key) = item;
          return SwitchListTile(
            value: _getValue(key),
            onChanged: (v) =>
                ref.read(_notifProvider.notifier).toggle(key, v),
            activeColor: AppColors.primary,
            title: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: scheme.onSurface,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
