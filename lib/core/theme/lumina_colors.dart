import 'package:flutter/material.dart';

abstract final class LuminaColors {
  // Light palette
  static const Color accent = Color(0xFF0D9488);
  static const Color primary = accent;

  static const Color accentDeep = Color(0xFF115E59);
  static const Color accentSoft = Color(0xFFF0FDFA);
  static const Color accentMuted = Color(0xFF99F6E4);

  static const Color cardMint = Color(0xFFD4F3EE);
  static const Color cardMintBorder = Color(0xFF96E2D4);

  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Colors.white;

  static const Color textMain = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);

  static const Color border = Color(0xFFE2E8F0);
  static const Color inputFill = Color(0xFFF1F5F9);

  // Dark palette
  static const Color darkAccent = Color(0xFF2DD4BF);
  static const Color darkBackground = Color(0xFF0B1117);
  static const Color darkSurface = Color(0xFF131C24);
  static const Color darkCardMint = Color(0xFF122C2A);
  static const Color darkCardMintBorder = Color(0xFF1E524D);
  static const Color darkTextMain = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF243240);
  static const Color darkInputFill = Color(0xFF1A2530);

  // Semantic colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color errorDeep = Color(0xFFB91C1C);
  static const Color errorSoft = Color(0xFFFEF2F2);
}
