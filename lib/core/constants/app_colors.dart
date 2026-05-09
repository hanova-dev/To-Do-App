// lib/core/constants/app_colors.dart
import 'package:flutter/material.dart';

/// Deep navy + gold dark-mode color palette.
class AppColors {
  AppColors._();

  // ── Base ─────────────────────────────────────────────────────────────────
  static const Color navy = Color(0xFF0D1B2A);
  static const Color navyLight = Color(0xFF162233);
  static const Color navyElevated = Color(0xFF1E2E42);

  // ── Accent ────────────────────────────────────────────────────────────────
  static const Color gold = Color(0xFFC9A84C);
  static const Color goldLight = Color(0xFFE8C96A);
  static const Color goldDim = Color(0xFF8A6E2F);

  // ── Text ──────────────────────────────────────────────────────────────────
  static const Color softWhite = Color(0xFFF5F5F0);
  static const Color textPrimary = Color(0xFFF5F5F0);
  static const Color textSecondary = Color(0xFF8FA3B8);
  static const Color textHint = Color(0xFF4A6480);

  // ── Surfaces ──────────────────────────────────────────────────────────────
  static const Color background = navy;
  static const Color surface = navyLight;
  static const Color surfaceElevated = navyElevated;
  static const Color glassBorder = Color(0x33C9A84C); // gold 20%

  // ── Priority ──────────────────────────────────────────────────────────────
  static const Color priorityLow = Color(0xFF22C55E);
  static const Color priorityMedium = Color(0xFFF59E0B);
  static const Color priorityHigh = Color(0xFFEF4444);

  // ── States ────────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF22C55E);
  static const Color overdue = Color(0xFFEF4444);
  static const Color countdown = Color(0xFFFF6B35); // urgent orange
  static const Color divider = Color(0x1FC9A84C);   // gold 12%
  static const Color cardShadow = Color(0x800D1B2A);

  // ── Legacy aliases (keep for backward compat during refactor) ────────────
  static const Color primary = gold;
  static const Color primaryLight = Color(0x33C9A84C);
  static const Color primaryDark = goldDim;
}
