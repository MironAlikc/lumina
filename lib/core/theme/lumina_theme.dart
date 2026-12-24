import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lumina/core/theme/lumina_input_border.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_dimensions.dart';

abstract final class LuminaTheme {
  static const Color accentColor = LuminaColors.accent;
  static const Color primaryColor = LuminaColors.primary;
  static const Color accentDeepColor = LuminaColors.accentDeep;
  static const Color accentSoftColor = LuminaColors.accentSoft;
  static const Color accentMutedColor = LuminaColors.accentMuted;
  static const Color backgroundColor = LuminaColors.background;
  static const Color textColor = LuminaColors.textMain;
  static const Color subTitleColor = LuminaColors.textSecondary;
  static const Color titleColor = LuminaColors.textMain;
  static const Color errorColor = LuminaColors.error;
  static const Color errorDeepColor = LuminaColors.errorDeep;
  static const Color errorSoftColor = LuminaColors.errorSoft;

  static final ThemeData lightTheme = _buildTheme(brightness: Brightness.light);
  static final ThemeData darkTheme = _buildTheme(brightness: Brightness.dark);

  static ThemeData _buildTheme({required Brightness brightness}) {
    final isDark = brightness == Brightness.dark;

    final scaffoldBg =
        isDark ? LuminaColors.darkBackground : LuminaColors.background;
    final surface = isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final textMain = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final textSecondary =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;
    final borderColor = isDark ? LuminaColors.darkBorder : LuminaColors.border;
    final inputFill =
        isDark ? LuminaColors.darkInputFill : LuminaColors.inputFill;
    final activeAccent = isDark ? LuminaColors.darkAccent : LuminaColors.accent;
    final secondaryAccent =
        isDark ? LuminaColors.accentMuted : LuminaColors.accentDeep;

    final scheme = ColorScheme.fromSeed(
      seedColor: activeAccent,
      brightness: brightness,
    ).copyWith(
      primary: activeAccent,
      secondary: secondaryAccent,
      error: LuminaColors.error,
      surface: surface,
      onSurface: textMain,
      surfaceTint: Colors.transparent,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      typography: _typography(scheme),
    );
    const radius = LuminaDimensions.borderRadiusMedium;
    final roundedShape = RoundedRectangleBorder(borderRadius: radius);

    return base.copyWith(
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: base.textTheme.apply(
        bodyColor: textMain,
        displayColor: textMain,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        // Flutter guesses this from the bar color, and takes a transparent
        // bar for a dark one: white clock on a white screen.
        systemOverlayStyle:
            isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        centerTitle: true,
        iconTheme: IconThemeData(color: textMain, size: 20),
        titleTextStyle: TextStyle(
          color: textMain,
          fontWeight: FontWeight.w700,
          fontSize: 18,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: LuminaDimensions.borderRadiusCard,
          side: BorderSide(color: borderColor.withValues(alpha: 0.7)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: LuminaDimensions.paddingM,
          vertical: LuminaDimensions.paddingM,
        ),
        hintStyle: TextStyle(
          color: textSecondary.withValues(alpha: 0.75),
          fontSize: 15,
        ),
        border: const LuminaInputBorder(
          borderRadius: radius,
          borderSide: BorderSide.none,
        ),
        focusedBorder: LuminaInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: activeAccent, width: 1.6),
        ),
        errorBorder: const LuminaInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: LuminaColors.error, width: 1.2),
        ),
        focusedErrorBorder: const LuminaInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: LuminaColors.error, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LuminaColors.accent,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(64, 48),
          shape: roundedShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: activeAccent,
          shape: roundedShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: secondaryAccent,
          side: BorderSide(color: borderColor),
          shape: roundedShape,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? surface : LuminaColors.textMain,
        contentTextStyle: TextStyle(
          color: isDark ? textMain : Colors.white,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LuminaDimensions.radiusSheet),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(LuminaDimensions.radiusSheet),
          ),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? activeAccent : null,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: activeAccent,
        linearTrackColor: borderColor,
      ),
      // One look for every switch (Expense/Income, currency…), matching the
      // History filter: solid teal when selected.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: surface,
          foregroundColor: textMain,
          selectedBackgroundColor: LuminaColors.accent,
          selectedForegroundColor: Colors.white,
          side: BorderSide(color: borderColor),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  /// Material spaces letters out for Roboto; with the system font of iPhone
  /// and Cyrillic text that looks loose.
  static Typography _typography(ColorScheme scheme) {
    final base = Typography.material2021(
      platform: defaultTargetPlatform,
      colorScheme: scheme,
    );
    return base.copyWith(
      englishLike: base.englishLike.apply(letterSpacingFactor: 0),
      dense: base.dense.apply(letterSpacingFactor: 0),
      tall: base.tall.apply(letterSpacingFactor: 0),
    );
  }

  static final List<BoxShadow> premiumShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.04),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static final List<BoxShadow> floatingShadow = [
    BoxShadow(
      color: LuminaColors.accent.withValues(alpha: 0.15),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  static final List<BoxShadow> subtleShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.02),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];
}
