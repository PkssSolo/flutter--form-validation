import 'package:flutter/material.dart';

/// Single source of truth for every color used in Ejari.
///
/// Screens and widgets must never declare inline colors; they read colors
/// from the active [ThemeData] (built in `AppTheme`) or, for semantic status
/// colors, directly from this class.
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // Light mode
  // ---------------------------------------------------------------------------
  static const Color lightPrimary = Color(0xFF0F766E);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFCCFBF1);
  static const Color lightOnPrimaryContainer = Color(0xFF042F2E);

  static const Color lightSecondary = Color(0xFFD97706);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFFFEF3C7);
  static const Color lightOnSecondaryContainer = Color(0xFF451A03);

  static const Color lightBackground = Color(0xFFF5F7FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFE8EDF2);

  static const Color lightTextPrimary = Color(0xFF1F2937);
  static const Color lightTextSecondary = Color(0xFF6B7280);
  static const Color lightDivider = Color(0xFFE5E7EB);

  // ---------------------------------------------------------------------------
  // Dark mode
  // ---------------------------------------------------------------------------
  static const Color darkPrimary = Color(0xFF2DD4BF);
  static const Color darkOnPrimary = Color(0xFF00201C);
  static const Color darkPrimaryContainer = Color(0xFF115E59);
  static const Color darkOnPrimaryContainer = Color(0xFFCCFBF1);

  static const Color darkSecondary = Color(0xFFFBBF24);
  static const Color darkOnSecondary = Color(0xFF2A1800);
  static const Color darkSecondaryContainer = Color(0xFF78350F);
  static const Color darkOnSecondaryContainer = Color(0xFFFEF3C7);

  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceVariant = Color(0xFF334155);

  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkDivider = Color(0xFF334155);

  // ---------------------------------------------------------------------------
  // Semantic status colors (shared by both modes)
  // ---------------------------------------------------------------------------
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);
  static const Color onStatus = Color(0xFFFFFFFF);

  static const Color transparent = Color(0x00000000);
}
