import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsState {
  final ThemeMode themeMode;
  final Locale locale;
  final double textScale;
  final bool highContrast;
  final bool reducedMotion;
  final String notificationSound;
  final String messageSound;
  final String callRingtone;

  const AppSettingsState({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('ar'),
    this.textScale = 1.0,
    this.highContrast = false,
    this.reducedMotion = false,
    this.notificationSound = 'nadeem_notify',
    this.messageSound = 'nadeem_message',
    this.callRingtone = 'nadeem_call',
  });

  AppSettingsState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    double? textScale,
    bool? highContrast,
    bool? reducedMotion,
    String? notificationSound,
    String? messageSound,
    String? callRingtone,
  }) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      textScale: textScale ?? this.textScale,
      highContrast: highContrast ?? this.highContrast,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      notificationSound: notificationSound ?? this.notificationSound,
      messageSound: messageSound ?? this.messageSound,
      callRingtone: callRingtone ?? this.callRingtone,
    );
  }
}

class AppSettingsNotifier extends StateNotifier<AppSettingsState> {
  AppSettingsNotifier() : super(const AppSettingsState()) {
    _load();
  }

  static const _kTheme = 'nadeem_theme_mode';
  static const _kLang = 'nadeem_locale';
  static const _kScale = 'nadeem_text_scale';
  static const _kContrast = 'nadeem_high_contrast';
  static const _kMotion = 'nadeem_reduced_motion';

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeStr = prefs.getString(_kTheme) ?? 'system';
      final langStr = prefs.getString(_kLang) ?? 'ar';
      final scale = prefs.getDouble(_kScale) ?? 1.0;
      final contrast = prefs.getBool(_kContrast) ?? false;
      final motion = prefs.getBool(_kMotion) ?? false;

      state = state.copyWith(
        themeMode: _parseTheme(themeStr),
        locale: Locale(langStr),
        textScale: scale.clamp(0.85, 1.35).toDouble(),
        highContrast: contrast,
        reducedMotion: motion,
      );
    } catch (error, stackTrace) {
      debugPrint('NADEEM settings load error: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  ThemeMode _parseTheme(String v) => switch (v) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTheme, mode.name);
  }

  Future<void> setLocale(Locale locale) async {
    state = state.copyWith(locale: locale);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLang, locale.languageCode);
  }

  Future<void> setTextScale(double scale) async {
    final clamped = scale.clamp(0.85, 1.35).toDouble();
    state = state.copyWith(textScale: clamped);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kScale, clamped);
  }

  Future<void> setHighContrast(bool value) async {
    state = state.copyWith(highContrast: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kContrast, value);
  }

  Future<void> setReducedMotion(bool value) async {
    state = state.copyWith(reducedMotion: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kMotion, value);
  }

  void setSounds({String? notify, String? message, String? call}) {
    state = state.copyWith(
      notificationSound: notify ?? state.notificationSound,
      messageSound: message ?? state.messageSound,
      callRingtone: call ?? state.callRingtone,
    );
  }
}

final appSettingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettingsState>(
  (ref) => AppSettingsNotifier(),
);
