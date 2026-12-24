import 'package:flutter/material.dart';

/// Rounded border for filled fields that keeps the floating label inside.
///
/// [OutlineInputBorder] puts the label on the top edge, where it hangs half
/// outside of a filled field that has no visible outline.
class LuminaInputBorder extends OutlineInputBorder {
  const LuminaInputBorder({super.borderSide, super.borderRadius});

  @override
  bool get isOutline => false;

  @override
  LuminaInputBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) {
    return LuminaInputBorder(
      borderSide: borderSide ?? this.borderSide,
      borderRadius: borderRadius ?? this.borderRadius,
    );
  }

  @override
  LuminaInputBorder scale(double t) => LuminaInputBorder(
        borderSide: borderSide.scale(t),
        borderRadius: borderRadius * t,
      );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is LuminaInputBorder ? _lerp(a, this, t) : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is LuminaInputBorder ? _lerp(this, b, t) : super.lerpTo(b, t);

  static LuminaInputBorder _lerp(
    LuminaInputBorder a,
    LuminaInputBorder b,
    double t,
  ) {
    return LuminaInputBorder(
      borderSide: BorderSide.lerp(a.borderSide, b.borderSide, t),
      borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t)!,
    );
  }

  /// The label is inside, so the outline needs no gap for it.
  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    super.paint(canvas, rect, textDirection: textDirection);
  }
}
