import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../core/l10n/app_strings.dart';
import '../../features/masul/services/masul_service.dart';
import '../auth/auth_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _uploadingAvatar = false;

  Future<void> _pickAndUpload(ImageSource source) async {
    Navigator.pop(context);
    final picker = ImagePicker();
    final picked = 
    await picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 800,
    );
    if (picked == null) return;

    setState(() => _uploadingAvatar = true);
    try {
      final url = await MasulService.uploadAvatar(File(picked.path));
      if (url != null && mounted) {
        final user = ref.read(authProvider).user;
        if (user != null) {
          ref.read(authProvider.notifier).updateUser(
                user.copyWith(avatarUrl: url),
              );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rasm yuklashda xato yuz berdi')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingAvatar = false);
    }
  }

  void _showAvatarPicker() {
    final scheme = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      backgroundColor: scheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              decoration: BoxDecoration(
                color: scheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text('Galereyadan tanlash',
                  style: GoogleFonts.inter(fontSize: 14)),
              onTap: () => _pickAndUpload(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text('Kamera',
                  style: GoogleFonts.inter(fontSize: 14)),
              onTap: () => _pickAndUpload(ImageSource.camera),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            _ProfileHeader(
              user: user,
              l10n: l10n,
              uploading: _uploadingAvatar,
              onAvatarTap: _showAvatarPicker,
            ),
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
            _MenuItem(
              icon: Icons.shield_outlined,
              label: l10n.privacyPolicy,
              onTap: () => context.push('/home/profile/privacy'),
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
  final bool uploading;
  final VoidCallback onAvatarTap;

  const _ProfileHeader({
    required this.user,
    required this.l10n,
    required this.uploading,
    required this.onAvatarTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      color: scheme.surface,
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          GestureDetector(
            onTap: uploading ? null : onAvatarTap,
            child: Stack(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: AppColors.avatarBg,
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: uploading
                        ? const Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : user.avatarUrl != null
                            ? Image.network(
                                user.avatarUrl!,
                                width: 72,
                                height: 72,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _Initials(user),
                              )
                            : _Initials(user),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: scheme.surface, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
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

class _Initials extends StatelessWidget {
  final UserModel user;
  const _Initials(this.user);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        user.initials,
        style: GoogleFonts.inter(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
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
