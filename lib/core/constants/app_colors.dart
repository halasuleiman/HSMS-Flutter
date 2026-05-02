import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primaryDark = Color(0xFF005461);
  static const Color primaryMedium = Color(0xFF0C7779);
  static const Color primaryLight = Color(0xFF249E94);
  static const Color primaryAccent = Color(0xFF3BC1A8);

  // Secondary Colors
  static const Color secondaryTeal = Color(0xFF80CED7);
  static const Color deepBlue = Color(0xFF2C3E50);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // Neutral Colors
  static const Color textDark = Color(0xFF1F2937);
  static const Color textMedium = Color(0xFF374151);
  static const Color textLight = Color(0xFF6B7280);
  static const Color textLighter = Color(0xFF9CA3AF);

  // Background Colors
  static const Color backgroundWhite = Colors.white;
  static const Color backgroundLight = Color(0xFFF9FAFB);
  static const Color backgroundGray = Color(0xFFF3F4F6);

  // Gradient Colors
  static const List<Color> primaryGradient = [
    primaryDark,
    primaryMedium,
    primaryLight,
    primaryAccent,
  ];

  static const List<Color> successGradient = [
    Color(0xFF10B981),
    Color(0xFF059669),
  ];

  static const List<Color> accentGradient = [
    primaryAccent,
    primaryLight,
  ];
}