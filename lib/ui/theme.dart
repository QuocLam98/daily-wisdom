import 'package:flutter/material.dart';

/// "Modern Vietnamese" (DEC-PER-002): đỏ son + vàng đồng, font hệ thống (DEC-PER-005).
class AppTheme {
  static const _seed = Color(0xFFB3261E);
  static const gold = Color(0xFFC9A227);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final scheme = ColorScheme.fromSeed(seedColor: _seed, brightness: b);
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
