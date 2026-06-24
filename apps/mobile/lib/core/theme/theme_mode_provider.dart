import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeModeKey = 'carspace_theme_mode';

enum CarSpaceThemePreference { light, dark, system }

extension CarSpaceThemePreferenceX on CarSpaceThemePreference {
  ThemeMode get themeMode => switch (this) {
        CarSpaceThemePreference.light => ThemeMode.light,
        CarSpaceThemePreference.dark => ThemeMode.dark,
        CarSpaceThemePreference.system => ThemeMode.system,
      };

  static CarSpaceThemePreference fromString(String? value) => switch (value) {
        'light' => CarSpaceThemePreference.light,
        'dark' => CarSpaceThemePreference.dark,
        _ => CarSpaceThemePreference.system,
      };

  String get storageValue => switch (this) {
        CarSpaceThemePreference.light => 'light',
        CarSpaceThemePreference.dark => 'dark',
        CarSpaceThemePreference.system => 'system',
      };
}

class ThemeModeNotifier extends StateNotifier<CarSpaceThemePreference> {
  ThemeModeNotifier() : super(CarSpaceThemePreference.system) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = CarSpaceThemePreferenceX.fromString(prefs.getString(_themeModeKey));
  }

  Future<void> setPreference(CarSpaceThemePreference preference) async {
    state = preference;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, preference.storageValue);
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, CarSpaceThemePreference>(
  (ref) => ThemeModeNotifier(),
);
