import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final ThemeMode themeMode;
  final String language;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.language = 'uz',
  });

  AppSettings copyWith({ThemeMode? themeMode, String? language}) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        language: language ?? this.language,
      );

  String get themeApiValue {
    switch (themeMode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  static ThemeMode themeModeFromApi(String s) {
    switch (s) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}

// main() da SharedPreferences.getInstance() bilan inject qilinadi
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override in ProviderScope');
});

class SettingsNotifier extends Notifier<AppSettings> {
  static const _themeKey = 'settings_theme';
  static const _langKey = 'settings_language';

  @override
  AppSettings build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final themeStr = prefs.getString(_themeKey) ?? 'system';
    final lang = prefs.getString(_langKey) ?? 'uz';
    return AppSettings(
      themeMode: AppSettings.themeModeFromApi(themeStr),
      language: lang,
    );
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    ref.read(sharedPreferencesProvider).setString(_themeKey, state.themeApiValue);
  }

  void setLanguage(String lang) {
    state = state.copyWith(language: lang);
    ref.read(sharedPreferencesProvider).setString(_langKey, lang);
  }

  void applyFromApi(Map<String, dynamic> apiPrefs) {
    final theme = apiPrefs['theme'] as String? ?? 'system';
    final lang = apiPrefs['language'] as String? ?? 'uz';
    state = AppSettings(
      themeMode: AppSettings.themeModeFromApi(theme),
      language: lang,
    );
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setString(_themeKey, state.themeApiValue);
    prefs.setString(_langKey, state.language);
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
