import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';

class AppSettings {
  final ThemeMode themeMode;
  final bool pushNotifications;
  final bool emailNotifications;
  final bool soundEffects;
  final bool onboardingSeen;
  final AppLang language;

  const AppSettings({
    this.themeMode = ThemeMode.dark,
    this.pushNotifications = true,
    this.emailNotifications = true,
    this.soundEffects = true,
    this.onboardingSeen = false,
    this.language = AppLang.id,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? pushNotifications,
    bool? emailNotifications,
    bool? soundEffects,
    bool? onboardingSeen,
    AppLang? language,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      soundEffects: soundEffects ?? this.soundEffects,
      onboardingSeen: onboardingSeen ?? this.onboardingSeen,
      language: language ?? this.language,
    );
  }

  static String _themeToString(ThemeMode m) {
    switch (m) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  static ThemeMode _themeFromString(String? v) {
    switch (v) {
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.dark;
    }
  }

  Map<String, dynamic> toJson() => {
        'themeMode': _themeToString(themeMode),
        'pushNotifications': pushNotifications,
        'emailNotifications': emailNotifications,
        'soundEffects': soundEffects,
        'onboardingSeen': onboardingSeen,
        'language': language.code,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        themeMode: _themeFromString(json['themeMode'] as String?),
        pushNotifications: json['pushNotifications'] as bool? ?? true,
        emailNotifications: json['emailNotifications'] as bool? ?? true,
        soundEffects: json['soundEffects'] as bool? ?? true,
        onboardingSeen: json['onboardingSeen'] as bool? ?? false,
        language: AppLangX.fromCode(json['language'] as String?),
      );
}