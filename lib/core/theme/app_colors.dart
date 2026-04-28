import 'package:flutter/material.dart';

/// DreamsPOS color palette — orange primary, neutral grays, semantic colors.
///
/// Values approximate the Figma tokens; once the user selects the main
/// dashboard frame in Figma Desktop we'll refine these via `get_variable_defs`.
class AppColors {
  AppColors._();

  // ── Brand ──────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFFFF9F43);
  static const Color primaryDark = Color(0xFFE68A1F);
  static const Color primaryLight = Color(0xFFFFE0BF);
  static const Color primarySurface = Color(0xFFFFF4E6);

  // ── Secondary accent ───────────────────────────────────────────────────
  static const Color secondary = Color(0xFF092C4C);

  // ── Neutrals ───────────────────────────────────────────────────────────
  static const Color background = Color(0xFFF5F6FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE6E9EF);
  static const Color divider = Color(0xFFF1F2F7);

  // ── Text ───────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1B2850);
  static const Color textSecondary = Color(0xFF5B6670);
  static const Color textMuted = Color(0xFF9AA3B2);
  static const Color textInverse = Color(0xFFFFFFFF);

  // ── Semantic ───────────────────────────────────────────────────────────
  static const Color success = Color(0xFF28C76F);
  static const Color successSurface = Color(0xFFE5F8EE);
  static const Color warning = Color(0xFFFF9F43);
  static const Color warningSurface = Color(0xFFFFF4E6);
  static const Color danger = Color(0xFFEA5455);
  static const Color dangerSurface = Color(0xFFFDECEC);
  static const Color info = Color(0xFF00CFE8);
  static const Color infoSurface = Color(0xFFE0F8FC);

  // ── Sidebar ────────────────────────────────────────────────────────────
  static const Color sidebarBackground = Color(0xFF0E2338);
  static const Color sidebarItemInactive = Color(0xFFB3BED0);
  static const Color sidebarItemActive = Color(0xFFFFFFFF);
  static const Color sidebarItemActiveBg = Color(0xFFFF9F43);
  static const Color sidebarSectionLabel = Color(0xFF7A8AA5);
}
