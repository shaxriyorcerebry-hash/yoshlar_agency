import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/l10n/app_strings.dart';
import '../auth/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final l10n = ref.watch(l10nProvider);
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n.profile),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _ProfileHeader(user: user, l10n: l10n),
            const SizedBox(height: 8),
            _MenuItem(
              icon: Icons.person_outline,
              label: l10n.editProfile,
              onTap: () => context.push('/home/profile/edit'),
            ),
            _MenuItem(
              icon: Icons.lock_outline,
              label: l10n.changePassword,
              onTap: () => context.push('/home/profile/password'),
            ),
            _MenuItem(
              icon: Icons.palette_outlined,
              label: l10n.langTheme,
              onTap: () => context.push('/home/profile/preferences'),
            ),
            _MenuItem(
              icon: Icons.notifications_outlined,
              label: 'Bildirishnomalar',
              onTap: () => context.push('/home/profile/notifications'),
            ),
            _MenuItem(
              icon: Icons.devices_outlined,
              label: l10n.sessions,
              onTap: () => context.push('/home/profile/sessions'),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: 52,
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await ref.read(authProvider.notifier).logout();
                    if (context.mounted) context.go('/login');
                  },
                  icon: const Icon(Icons.logout, size: 18, color: Colors.white),
                  label: Text(
                    l10n.logout,
                    style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final UserModel user;
  final AppStrings l10n;
  const _ProfileHeader({required this.user, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      color: scheme.surface,
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
                color: AppColors.avatarBg, shape: BoxShape.circle),
            child: Center(
              child: Text(
                user.initials,
                style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _Badge(label: l10n.employee, color: AppColors.primary),
                    const SizedBox(width: 6),
                    _Badge(
                        label: user.district,
                        color: AppColors.textSecondary),
                  ],
                ),
                const SizedBox(height: 4),
                Text(user.email,
                    style: GoogleFonts.inter(
                        fontSize: 12, color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white)),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuItem(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      color: scheme.surface,
      child: ListTile(
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.navActiveBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        title: Text(label,
            style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: scheme.onSurface)),
        trailing:
            Icon(Icons.chevron_right, size: 18, color: scheme.onSurfaceVariant),
        onTap: onTap,
      ),
    );
  }
}
