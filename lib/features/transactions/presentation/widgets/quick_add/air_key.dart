import 'package:flutter/material.dart';
import 'package:lumina/core/theme/lumina_colors.dart';

class AirKey extends StatelessWidget {
  const AirKey({
    super.key,
    required this.label,
    required this.onTap,
    this.displayLabel,
    this.onLongPress,
  });

  /// Value sent to the input logic ('0'–'9', '.', '⌫').
  final String label;

  /// What the user sees, e.g. ',' for the decimal key in ru/uk.
  final String? displayLabel;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final isDeleteKey = label == '⌫';
    final isDotKey = label == '.';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final bgColor = isDeleteKey
        ? (isDark ? const Color(0xFF3B1A20) : const Color(0xFFFFF1F2))
        : (isDark ? LuminaColors.darkInputFill : const Color(0xFFF8FAFC));
    final iconColor = isDeleteKey ? LuminaColors.error : mainText;

    return Semantics(
      button: true,
      label: displayLabel ?? label,
      excludeSemantics: true,
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          width: 66,
          height: 66,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: bgColor,
            boxShadow: [
              BoxShadow(
                color: isDeleteKey
                    ? LuminaColors.error.withValues(alpha: 0.16)
                    : Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
                blurRadius: 10,
                offset: const Offset(3, 4),
              ),
              if (!isDark)
                const BoxShadow(
                  color: Colors.white,
                  blurRadius: 6,
                  offset: Offset(-3, -3),
                ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onTap,
              onLongPress: onLongPress,
              splashColor: isDeleteKey
                  ? LuminaColors.error.withValues(alpha: 0.15)
                  : LuminaColors.primary.withValues(alpha: 0.12),
              highlightColor: Colors.transparent,
              child: Center(
                child: isDeleteKey
                    ? const Icon(
                        Icons.backspace_rounded,
                        color: LuminaColors.error,
                        size: 22,
                      )
                    : Text(
                        displayLabel ?? label,
                        style: TextStyle(
                          fontSize: isDotKey ? 28 : 24,
                          fontWeight: FontWeight.w600,
                          color: iconColor,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
