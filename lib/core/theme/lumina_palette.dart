import 'package:flutter/material.dart';
import 'package:lumina/core/theme/lumina_colors.dart';

/// Theme-aware colors: `context.palette.textMain` instead of repeating
/// `isDark ? LuminaColors.darkTextMain : LuminaColors.textMain` everywhere
/// (forgetting that ternary is how screens end up light in dark mode).
class LuminaPalette {
  const LuminaPalette._(this.isDark);

  final bool isDark;

  Color get background =>
      isDark ? LuminaColors.darkBackground : LuminaColors.background;
  Color get surface => isDark ? LuminaColors.darkSurface : LuminaColors.surface;
  Color get textMain =>
      isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
  Color get textSecondary =>
      isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;
  Color get border => isDark ? LuminaColors.darkBorder : LuminaColors.border;
  Color get inputFill =>
      isDark ? LuminaColors.darkInputFill : LuminaColors.inputFill;
  Color get cardMint =>
      isDark ? LuminaColors.darkCardMint : LuminaColors.cardMint;
  Color get cardMintBorder =>
      isDark ? LuminaColors.darkCardMintBorder : LuminaColors.cardMintBorder;

  /// Text on mint/accent-tinted backgrounds.
  Color get onMint =>
      isDark ? LuminaColors.darkTextMain : LuminaColors.accentDeep;
}

extension LuminaPaletteX on BuildContext {
  LuminaPalette get palette =>
      LuminaPalette._(Theme.of(this).brightness == Brightness.dark);
}
