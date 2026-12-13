import 'package:flutter/material.dart';

class BorrowBoxTheme {
  static const seed = Color(0xFF35685E);

  static ThemeData light() {
    final colors = ColorScheme.fromSeed(seedColor: seed);
    return ThemeData(
      colorScheme: colors,
      useMaterial3: true,
      inputDecorationTheme: InputDecorationTheme(
        border: const OutlineInputBorder(),
        isDense: true,
        filled: true,
        fillColor: colors.surfaceContainerLowest,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
      ),
      appBarTheme: const AppBarTheme(centerTitle: false),
      cardTheme: const CardThemeData(elevation: 1, margin: EdgeInsets.zero),
    );
  }
}
