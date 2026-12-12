import 'package:flutter/material.dart';

/// Core color tokens for the PulseTrade dark trading terminal design system.
abstract final class AppColors {
  // Surfaces & canvases
  static const Color background = Color(0xFF0A0E14);
  static const Color surface = Color(0xFF111622);
  static const Color surfaceElevated = Color(0xFF161D2B);
  static const Color surfaceHighlight = Color(0xFF1E2738);

  // Borders & dividers
  static const Color border = Color(0xFF242E42);
  static const Color borderSubtle = Color(0xFF192132);

  // Typography
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  // Trading semantics
  static const Color bullish = Color(0xFF00C853);
  static const Color bullishSoft = Color(0x2200C853);
  static const Color bullishDepth = Color(0x2E00C853);

  static const Color bearish = Color(0xFFFF3B5C);
  static const Color bearishSoft = Color(0x22FF3B5C);
  static const Color bearishDepth = Color(0x2EFF3B5C);

  // Accents & status
  static const Color accent = Color(0xFF38BDF8);
  static const Color accentSoft = Color(0x1F38BDF8);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0x22F59E0B);
}
