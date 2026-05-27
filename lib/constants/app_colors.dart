import 'package:flutter/material.dart';

/// App-wide color tokens.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF6C5CE7);
  static const Color primaryDark = Color(0xFF5346D6);
  static const Color secondary = Color(0xFF00CEC9);
  static const Color accent = Color(0xFFFF7675);

  static const Color background = Color(0xFF0F0F14);
  static const Color surface = Color(0xFF1A1A24);
  static const Color surfaceLight = Color(0xFF252532);
  static const Color card = Color(0xFF1E1E2A);

  static const Color textPrimary = Color(0xFFF5F5F7);
  static const Color textSecondary = Color(0xFF9A9AAF);
  static const Color textMuted = Color(0xFF6B6B80);

  static const Color border = Color(0xFF2E2E3D);
  static const Color success = Color(0xFF00B894);
  static const Color warning = Color(0xFFFDCB6E);
  static const Color error = Color(0xFFE17055);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFF8B7CF7)],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A1535), background],
  );
}
