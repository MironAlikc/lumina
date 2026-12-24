import 'dart:math' as math;

import 'package:flutter/material.dart';

abstract final class LuminaDimensions {
  static const double radiusSmall = 10.0;
  static const double radiusMedium = 16.0;
  static const double radiusCard = 20.0;
  static const double radiusSheet = 24.0;
  static const double radiusLarge = 28.0;

  static const BorderRadius borderRadiusSmall =
      BorderRadius.all(Radius.circular(radiusSmall));
  static const BorderRadius borderRadiusMedium =
      BorderRadius.all(Radius.circular(radiusMedium));
  static const BorderRadius borderRadiusCard =
      BorderRadius.all(Radius.circular(radiusCard));
  static const BorderRadius borderRadiusSheet =
      BorderRadius.all(Radius.circular(radiusSheet));
  static const BorderRadius borderRadiusLarge =
      BorderRadius.all(Radius.circular(radiusLarge));

  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 20.0;
  static const double paddingXL = 24.0;

  static const double buttonHeight = 52.0;
  static const double inputHeight = 52.0;
  static const double navBarHeight = 64.0;

  /// Distance from the screen edge to the floating nav bar.
  static double navBarGap(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).bottom;
    // Android navigation buttons need their whole area; the thin gesture
    // line of iPhone and Android only needs to stay visible.
    return inset > 40 ? inset + 8 : math.max(inset - 14, 16);
  }

  /// Bottom padding that lets the last item scroll clear of the nav bar.
  static double navBarSpace(BuildContext context) =>
      navBarGap(context) + navBarHeight + 24;
}
