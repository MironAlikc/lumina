import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/features/settings/presentation/cubits/currency_cubit.dart';

class AmountDisplay extends StatelessWidget {
  const AmountDisplay({
    super.key,
    required this.amount,
    this.alignment = Alignment.centerRight,
  });

  final Alignment alignment;

  /// Raw keypad input: digits with an optional '.' (e.g. "1500.5", "12.").
  final String amount;

  /// "1500.5" -> "1 500,5" (ru) / "1,500.5" (en). Keeps a trailing separator
  /// and typed fraction digits as they are, so the user sees what they type.
  static String formatInput(String raw, String locale) {
    if (raw.isEmpty) return '0';
    final format = NumberFormat.decimalPattern(locale);
    final dot = raw.indexOf('.');
    final intPart = dot < 0 ? raw : raw.substring(0, dot);
    final grouped = format.format(int.tryParse(intPart) ?? 0);
    if (dot < 0) return grouped;
    return '$grouped${format.symbols.DECIMAL_SEP}${raw.substring(dot + 1)}';
  }

  @override
  Widget build(BuildContext context) {
    final currencySymbol = context.watch<CurrencyCubit>().state.symbol;
    final locale = Localizations.localeOf(context).toString();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        alignment: alignment,
        child: FittedBox(
          alignment: alignment,
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                formatInput(amount, locale),
                style: TextStyle(
                  fontFeatures: const [FontFeature.tabularFigures()],
                  fontSize: 56,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.0,
                  color: mainText,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                currencySymbol,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: secondaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
