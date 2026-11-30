import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core_colors.dart';

enum AppPalette {
  indigo('Indigo', ktPrimary),
  forest('Forest', Color(0xff355e4d)),
  ocean('Ocean', ktSky700),
  plum('Plum', ktPurple700),
  terracotta('Terracotta', ktOrange700);

  const AppPalette(this.label, this.seed);
  final String label;
  final Color seed;

  static const preferenceKey = 'appColorPalette';

  static AppPalette read(SharedPreferences prefs) {
    final name = prefs.getString(preferenceKey);
    return values.firstWhere((p) => p.name == name, orElse: () => indigo);
  }

  ThemeData theme(Brightness brightness) => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: brightness),
    fontFamily: 'Plus Jakarta Sans',
  );
}

// Keep existing installs and the home-screen toggle on the same preference.
// An absent override means that Flutter follows the device brightness.
ThemeMode readThemeMode(SharedPreferences prefs) => switch (prefs.getBool(
  'darkMode',
)) {
  true => ThemeMode.dark,
  false => ThemeMode.light,
  null => ThemeMode.system,
};

Future<bool> saveThemeMode(SharedPreferences prefs, ThemeMode mode) =>
    mode == ThemeMode.system
        ? prefs.remove('darkMode')
        : prefs.setBool('darkMode', mode == ThemeMode.dark);
