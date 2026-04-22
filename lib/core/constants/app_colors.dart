// lib/core/constants/app_colors.dart
import 'package:flutter/material.dart';

/// Centralized color palette for the app.
class AppColors {
  AppColors._();

  // Primary palette — deep indigo
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFFEEF2FF);
  static const Color primaryDark = Color(0xFF3730A3);

  // Surfaces
  static const Color background = Color(0xFFF8F9FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E1B4B);

  // Priority colors
  static const Color priorityLow = Color(0xFF22C55E);    // green
  static const Color priorityMedium = Color(0xFFF59E0B); // amber
  static const Color priorityHigh = Color(0xFFEF4444);   // red

  // Text
  static const Color textPrimary = Color(0xFF1E1B4B);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFFD1D5DB);

  // Misc
  static const Color divider = Color(0xFFE5E7EB);
  static const Color success = Color(0xFF10B981);
  static const Color overdue = Color(0xFFDC2626);
  static const Color cardShadow = Color(0x1A4F46E5);
}
