import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'providers.dart';

enum ThemeModeOption { system, light, dark }

class ThemeState {
  final ThemeModeOption themeModeOption;
  final ThemeMode themeMode;

  const ThemeState({
    required this.themeModeOption,
    required this.themeMode,
  });

  ThemeState copyWith({
    ThemeModeOption? themeModeOption,
    ThemeMode? themeMode,
  }) {
    return ThemeState(
      themeModeOption: themeModeOption ?? this.themeModeOption,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

class ThemeController extends StateNotifier<ThemeState> {
  final FlutterSecureStorage _storage;

  static const _themeKey = 'theme_mode';

  ThemeController(this._storage)
      : super(const ThemeState(
          themeModeOption: ThemeModeOption.system,
          themeMode: ThemeMode.system,
        )) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final savedTheme = await _storage.read(key: _themeKey);
      final themeOption = _parseThemeOption(savedTheme);
      final themeMode = _mapToThemeMode(themeOption);

      state = ThemeState(
        themeModeOption: themeOption,
        themeMode: themeMode,
      );
    } catch (e) {
      // Keep default theme if loading fails
    }
  }

  ThemeModeOption _parseThemeOption(String? themeString) {
    switch (themeString) {
      case 'light':
        return ThemeModeOption.light;
      case 'dark':
        return ThemeModeOption.dark;
      case 'system':
      default:
        return ThemeModeOption.system;
    }
  }

  ThemeMode _mapToThemeMode(ThemeModeOption option) {
    switch (option) {
      case ThemeModeOption.light:
        return ThemeMode.light;
      case ThemeModeOption.dark:
        return ThemeMode.dark;
      case ThemeModeOption.system:
        return ThemeMode.system;
    }
  }

  Future<void> toggle() async {
    final current = state.themeModeOption;
    final next = current == ThemeModeOption.dark ? ThemeModeOption.light : ThemeModeOption.dark;
    await setThemeMode(next);
  }

  Future<void> setThemeMode(ThemeModeOption option) async {
    try {
      await _storage.write(key: _themeKey, value: option.name);
      state = state.copyWith(
        themeModeOption: option,
        themeMode: _mapToThemeMode(option),
      );
    } catch (e) {
      // Handle error if needed
    }
  }
}

final themeControllerProvider =
    StateNotifierProvider<ThemeController, ThemeState>((ref) {
  return ThemeController(ref.watch(secureStorageProvider));
});

final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(themeControllerProvider).themeMode;
});
