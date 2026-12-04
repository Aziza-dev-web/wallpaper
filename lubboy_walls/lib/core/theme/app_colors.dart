import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color darkBackground = Color(0xFF0E0E12);
  static const Color darkSurface = Color(0xFF17171F);
  static const Color darkCard = Color(0xFF1F1F2B);

  static const Color lightBackground = Color(0xFFF6F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFECEEF5);

  static const Color accentPurple = Color(0xFF7C3AED);
  static const Color accentBlue = Color(0xFF3B82F6);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [accentPurple, accentBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Color proGold = Color(0xFFFFC93C);
  static const Color proGoldDark = Color(0xFFE09F1F);

  static const LinearGradient proGradient = LinearGradient(
    colors: [proGold, proGoldDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);
  static const Color textSecondaryLight = Color(0xFF6B7280);
}
