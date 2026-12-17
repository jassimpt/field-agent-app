import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const warning = Color(0xFF905000);
  static const primary = Color(0xFF006855);
  static const ink = Color(0xFF152D2A);
  static const border = Color(0xFFCFDAD7);
  static const mint = Color(0xFFE1F5EC);
  static final outline = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: border),
  );

  static final light = ThemeData(
    scaffoldBackgroundColor: const Color(0xFFF7FAF9),
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
    ).copyWith(primary: primary, onSurface: ink),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: outline,
      enabledBorder: outline,
      focusedBorder: outline.copyWith(
        borderSide: const BorderSide(color: primary, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}
