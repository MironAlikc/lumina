import 'package:flutter/material.dart';
import 'package:lumina/core/theme/lumina_dimensions.dart';

/// Floating snack bar that sits above the app's floating nav bar instead of
/// covering it. Replaces any snack bar that is currently shown.
abstract final class LuminaSnackBar {
  static void show(
    ScaffoldMessengerState messenger, {
    required String message,
    String? detail,
    Color? iconColor,
    String? actionLabel,
    VoidCallback? onAction,
    IconData? icon,
    Duration duration = const Duration(seconds: 4),
  }) {
    final bottomInset = MediaQuery.paddingOf(messenger.context).bottom;
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: duration,
          // Newer Flutter keeps snack bars with an action on screen until
          // dismissed; "Undo" is a convenience, so let it time out.
          persist: false,
          margin: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            // nav bar height + its bottom gap (see MainShellScreen) + spacing
            LuminaDimensions.navBarHeight + 14 + 10 + bottomInset,
          ),
          content: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: iconColor ?? Colors.white70),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: detail == null
                    ? Text(message)
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            message,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            detail,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
          action: actionLabel != null && onAction != null
              ? SnackBarAction(label: actionLabel, onPressed: onAction)
              : null,
        ),
      );
  }
}
