import 'package:flutter/material.dart';

class CampusColors {
  static const green = Color(0xFF195B3C),
      dark = Color(0xFF123E2D),
      gray = Color(0xFFA7AAAD),
      paper = Color(0xFFF5F7F5),
      ink = Color(0xFF203C31),
      muted = Color(0xFF617169),
      line = Color(0xFFE0E7E2),
      soft = Color(0xFFEAF1EC);
}

ThemeData campusTheme() => ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: CampusColors.paper,
  colorScheme: ColorScheme.fromSeed(
    seedColor: CampusColors.green,
    primary: CampusColors.green,
    secondary: CampusColors.dark,
    surface: Colors.white,
    onSurface: CampusColors.ink,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: CampusColors.paper,
    surfaceTintColor: Colors.transparent,
    centerTitle: false,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: CampusColors.line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: CampusColors.line),
    ),
    contentPadding: const EdgeInsets.all(16),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(48, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  navigationBarTheme: const NavigationBarThemeData(
    backgroundColor: Colors.white,
    indicatorColor: CampusColors.soft,
    height: 74,
  ),
  snackBarTheme: const SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: CampusColors.dark,
  ),
);
