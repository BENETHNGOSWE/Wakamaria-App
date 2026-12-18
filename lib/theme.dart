import 'package:flutter/material.dart';

/// The same palette as the website, so the app and the site read as one thing.
class Palette {
  static const green = Color(0xFF166343);
  static const deepGreen = Color(0xFF0F4A32);
  static const ink = Color(0xFF1B2A22);
  static const muted = Color(0xFF6C7C73);
  static const page = Color(0xFFF6F8F5);
  static const card = Colors.white;
  static const border = Color(0xFFE8EEE8);
  static const soft = Color(0xFFF8FAF8);
  static const risk = Color(0xFFB5651D);
  static const riskSoft = Color(0xFFFFF7EF);
  static const win = Color(0xFF137A46);
  static const winSoft = Color(0xFFE7F5EC);
  static const lose = Color(0xFFB3261E);
  static const loseSoft = Color(0xFFFDECEA);
}

class AppTheme {
  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Palette.green,
        primary: Palette.green,
      ),
      scaffoldBackgroundColor: Palette.page,
    );
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Palette.page,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Palette.ink,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: Palette.ink,
        displayColor: Palette.ink,
      ),
    );
  }
}

/// 1.5 -> "1.50", 2.0 -> "2.00"
String fmtOdds(double value) {
  if (value <= 0) return '-';
  return value.toStringAsFixed(2);
}
