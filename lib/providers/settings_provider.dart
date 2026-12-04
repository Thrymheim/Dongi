// تنظیمات اپ: صدا، لرزش و حالت نمایش
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/storage_service.dart';
import 'storage_provider.dart';

@immutable
class AppSettings {
  final bool soundEnabled;
  final bool hapticEnabled;
  final ThemeMode themeMode;

  const AppSettings({
    required this.soundEnabled,
    required this.hapticEnabled,
    required this.themeMode,
  });

  AppSettings copyWith({
    bool? soundEnabled,
    bool? hapticEnabled,
    ThemeMode? themeMode,
  }) =>
      AppSettings(
        soundEnabled: soundEnabled ?? this.soundEnabled,
        hapticEnabled: hapticEnabled ?? this.hapticEnabled,
        themeMode: themeMode ?? this.themeMode,
      );
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._storage) : super(_fromStorage(_storage));

  final StorageService _storage;

  static AppSettings _fromStorage(StorageService storage) => AppSettings(
        soundEnabled: storage.soundEnabled,
        hapticEnabled: storage.hapticEnabled,
        themeMode: _themeFromKey(storage.themeMode),
      );

  static ThemeMode _themeFromKey(String key) {
    switch (key) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _themeToKey(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  Future<void> setSoundEnabled(bool value) async {
    await _storage.setSoundEnabled(value);
    state = state.copyWith(soundEnabled: value);
  }

  Future<void> setHapticEnabled(bool value) async {
    await _storage.setHapticEnabled(value);
    state = state.copyWith(hapticEnabled: value);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _storage.setThemeMode(_themeToKey(mode));
    state = state.copyWith(themeMode: mode);
  }
}

final StateNotifierProvider<SettingsNotifier, AppSettings> settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>(
  (ref) => SettingsNotifier(ref.read(storageServiceProvider)),
);
