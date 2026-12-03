import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:southsea_cinema/constants.dart';

const String prefLightMode = 'user_light_mode';

const Color cinemaLightBackground = Color(0xFFF2F4F8);

final ValueNotifier<ThemeMode> themeModeNotifier = ValueNotifier<ThemeMode>(
  ThemeMode.dark,
);

Future<void> loadThemeMode() async {
  final SharedPreferencesAsync prefs = SharedPreferencesAsync();
  final bool? savedLightMode = await prefs.getBool(prefLightMode);

  if (savedLightMode == true) {
    themeModeNotifier.value = ThemeMode.light;
  } else {
    themeModeNotifier.value = ThemeMode.dark;
  }
}

ThemeData buildDarkTheme() {
  return ThemeData.dark().copyWith(
    scaffoldBackgroundColor: cinemaBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: cinemaBrand,
      brightness: Brightness.dark,
      primary: cinemaBrand,
      surface: cinemaSurface,
      onSurface: cinemaFontWhite,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: cinemaSurface,
      iconTheme: IconThemeData(color: cinemaBrand),
      titleTextStyle: cinemaHeaderStyle,
      elevation: 0,
    ),
    drawerTheme: const DrawerThemeData(backgroundColor: cinemaBackground),
  );
}

ThemeData buildLightTheme() {
  return ThemeData.light().copyWith(
    scaffoldBackgroundColor: cinemaLightBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: cinemaBrand,
      brightness: Brightness.light,
      primary: cinemaBrand,
      surface: Colors.white,
      onSurface: cinemaBackground,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      iconTheme: IconThemeData(color: cinemaBrand),
      titleTextStyle: TextStyle(
        color: cinemaBackground,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
      elevation: 0,
    ),
    drawerTheme: const DrawerThemeData(backgroundColor: cinemaLightBackground),
  );
}
