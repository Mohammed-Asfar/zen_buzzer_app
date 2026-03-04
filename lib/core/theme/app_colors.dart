import 'package:flutter/material.dart';

/// ZENITH'26 brand color palette for ZenBuzzer.
class AppColors {
  AppColors._();

  // Backgrounds
  static const Color backgroundPrimary = Color(0xFF0A0C10);
  static const Color backgroundSecondary = Color(0xFF12151C);
  static const Color backgroundHover = Color(0xFF161921);
  static const Color surface = Color(0xFF1A1D26);

  // Accent (Gold)
  static const Color accentGold = Color(0xFFC8A855);
  static const Color accentGoldHover = Color(0xFFB8963E);
  static const Color accentGoldLight = Color(0xFFE0C97A);

  // Text
  static const Color textPrimary = Color(0xFFEAE6DF);
  static const Color textMuted = Color(0xFF9A9489);
  static const Color textOnGold = Color(0xFF0A0C10);

  // Borders
  static const Color border = Color(0xFF2A2520);
  static const Color borderLight = Color(0xFF3A3530);

  // Status
  static const Color success = Color(0xFF4ADE80);
  static const Color danger = Color(0xFFF87171);
  static const Color warning = Color(0xFFFBBF24);
  static const Color info = Color(0xFF60A5FA);

  // Buzzer states
  static const Color buzzerIdle = Color(0xFF6B7280);
  static const Color buzzerOpen = success;
  static const Color buzzerClosed = danger;
}
