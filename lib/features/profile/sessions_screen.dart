import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/profile_service.dart';
import '../../core/utils/error_handler.dart';

final _sessionsProvider =
    FutureProvider.autoDispose<List<SessionModel>>((ref) async {
  return ProfileService.getSessions();
});

class SessionsScreen extends ConsumerWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_sessionsProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        leading: const BackButton(),
        title: const Text('Faol sessiyalar'),
        actions: [
          async.maybeWhen(
            data: (sessions) {
              final hasOthers = sessions.any((s) => !s.isCurrent);
              if (!hasOthers) return const SizedBox.shrink();
              return TextButton(
                onPressed: () => _deleteAll(context, ref),
                child: Text(
                  'Barchasini o\'chirish',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: async.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.error),
              const SizedBox(height: 12),
              Text('Yuklab bo\'lmadi',
                  style: GoogleFonts.inter(color: scheme.onSurfaceVariant)),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => ref.invalidate(_sessionsProvider),
                child: const Text('Qayta urinish'),
              ),
            ],
          ),
        ),
        data: (sessions) => _SessionList(sessions: sessions),
      ),
    );
  }

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Barcha sessiyalar'),
        content: const Text(
            'Joriy sessiyadan tashqari barchasi o\'chiriladi. Davom etasizmi?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Bekor')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('O\'chirish',
                style: GoogleFonts.inter(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      final count = await ProfileService.deleteAllSessions();
      ref.invalidate(_sessionsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$count ta sessiya o\'chirildi'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } on DioException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(getErrorMessage(e)),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}

class _SessionList extends ConsumerWidget {
  final List<SessionModel> sessions;
  const _SessionList({required this.sessions});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: sessions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _SessionCard(
        session: sessions[i],
        onDelete: sessions[i].isCurrent
            ? null
            : () => _deleteOne(context, ref, sessions[i]),
      ),
    );
  }

  Future<void> _deleteOne(
      BuildContext context, WidgetRef ref, SessionModel session) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sessiyani o\'chirish'),
        content: Text('${session.ip} — bu sessiyani tugatilsinmi?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Bekor')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('O\'chirish',
                style: GoogleFonts.inter(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ProfileService.deleteSession(session.id);
      ref.invalidate(_sessionsProvider);
    } on DioException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(getErrorMessage(e)),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}

class _SessionCard extends StatelessWidget {
  final SessionModel session;
  final VoidCallback? onDelete;

  const _SessionCard({required this.session, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: session.isCurrent
            ? Border.all(color: AppColors.primary, width: 1.5)
            : Border.all(color: Theme.of(context).dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: session.isCurrent
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _deviceIcon(session.userAgent),
              color: session.isCurrent
                  ? AppColors.primary
                  : scheme.onSurfaceVariant,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        session.ip,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    if (session.isCurrent)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Joriy',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _shortAgent(session.userAgent),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'So\'nggi faollik: ${_fmtDate(session.lastActiveAt)}',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (onDelete != null)
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.logout_rounded,
                  size: 18, color: AppColors.error),
              tooltip: 'Sessiyani tugatish',
            ),
        ],
      ),
    );
  }

  IconData _deviceIcon(String ua) {
    final lower = ua.toLowerCase();
    if (lower.contains('android') || lower.contains('ios')) {
      return Icons.smartphone_outlined;
    }
    if (lower.contains('okhttp') || lower.contains('dart')) {
      return Icons.phone_android_outlined;
    }
    return Icons.computer_outlined;
  }

  String _shortAgent(String ua) {
    if (ua.isEmpty) return 'Noma\'lum qurilma';
    if (ua.contains('okhttp')) return 'Android ilovasi';
    if (ua.contains('Android')) {
      final m = RegExp(r'Android ([0-9.]+)').firstMatch(ua);
      return m != null ? 'Android ${m.group(1)}' : 'Android';
    }
    if (ua.contains('iPhone') || ua.contains('iPad')) return 'iOS qurilma';
    if (ua.contains('Chrome')) return 'Chrome brauzer';
    if (ua.contains('Firefox')) return 'Firefox brauzer';
    return ua.length > 40 ? '${ua.substring(0, 40)}...' : ua;
  }

  String _fmtDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year} '
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }
}
