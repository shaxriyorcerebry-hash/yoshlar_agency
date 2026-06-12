import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/profile_service.dart';
import '../../core/l10n/app_strings.dart';

class PreferencesScreen extends ConsumerStatefulWidget {
  const PreferencesScreen({super.key});

  @override
  ConsumerState<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends ConsumerState<PreferencesScreen> {
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadFromApi();
  }

  Future<void> _loadFromApi() async {
    try {
      final prefs = await ProfileService.getPreferences();
      if (mounted) {
        ref.read(settingsProvider.notifier).applyFromApi(prefs);
      }
    } catch (_) {
      // Server xato bo'lsa local state saqlanadi
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveTheme(ThemeMode mode) async {
    ref.read(settingsProvider.notifier).setThemeMode(mode);
    setState(() => _saving = true);
    try {
      await ProfileService.updatePreferences(
        theme: AppSettings(themeMode: mode).themeApiValue,
      );
    } on DioException catch (_) {
      // Silent — local state allaqachon yangilandi
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveLanguage(String lang) async {
    ref.read(settingsProvider.notifier).setLanguage(lang);
    setState(() => _saving = true);
    try {
      await ProfileService.updatePreferences(language: lang);
    } on DioException catch (_) {
      // Silent
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final l10n = ref.watch(l10nProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(l10n.langTheme),
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _Card(
                    title: l10n.theme,
                    child: Column(
                      children: [
                        _RadioItem<ThemeMode>(
                          value: ThemeMode.system,
                          groupValue: settings.themeMode,
                          label: l10n.systemTheme,
                          onChanged: _saveTheme,
                        ),
                        _RadioItem<ThemeMode>(
                          value: ThemeMode.light,
                          groupValue: settings.themeMode,
                          label: l10n.lightThemeLabel,
                          onChanged: _saveTheme,
                        ),
                        _RadioItem<ThemeMode>(
                          value: ThemeMode.dark,
                          groupValue: settings.themeMode,
                          label: l10n.darkThemeLabel,
                          onChanged: _saveTheme,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _Card(
                    title: l10n.language,
                    child: Column(
                      children: [
                        _RadioItem<String>(
                          value: 'uz',
                          groupValue: settings.language,
                          label: l10n.uzbek,
                          onChanged: _saveLanguage,
                        ),
                        _RadioItem<String>(
                          value: 'ru',
                          groupValue: settings.language,
                          label: l10n.russian,
                          onChanged: _saveLanguage,
                        ),
                        _RadioItem<String>(
                          value: 'en',
                          groupValue: settings.language,
                          label: l10n.english,
                          onChanged: _saveLanguage,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _RadioItem<T> extends StatelessWidget {
  final T value;
  final T groupValue;
  final String label;
  final ValueChanged<T> onChanged;

  const _RadioItem({
    required this.value,
    required this.groupValue,
    required this.label,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return RadioListTile<T>(
      value: value,
      groupValue: groupValue,
      activeColor: AppColors.primary,
      contentPadding: EdgeInsets.zero,
      title: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 14,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final Widget child;
  const _Card({required this.title, required this.child});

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
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}
