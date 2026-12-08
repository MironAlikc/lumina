import 'package:flutter/material.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_dimensions.dart';
import 'package:lumina/features/accounts/domain/entities/account.dart';
import 'package:lumina/l10n/app_localizations.dart';

class ReceiptAccountPicker extends StatelessWidget {
  const ReceiptAccountPicker({
    super.key,
    required this.accounts,
    required this.value,
    required this.onChanged,
  });

  final List<Account> accounts;
  final String? value;
  final ValueChanged<String?> onChanged;

  static String? resolve(List<Account> accounts, String? selected) {
    if (accounts.isEmpty) return null;
    return accounts.any((a) => a.id == selected) ? selected : accounts.first.id;
  }

  @override
  Widget build(BuildContext context) {
    if (accounts.isEmpty) return const SizedBox.shrink();
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? LuminaColors.darkSurface : LuminaColors.surface,
        borderRadius: LuminaDimensions.borderRadiusMedium,
        border: Border.all(
          color: isDark ? LuminaColors.darkBorder : LuminaColors.border,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: resolve(accounts, value),
          isExpanded: true,
          dropdownColor:
              isDark ? LuminaColors.darkSurface : LuminaColors.surface,
          hint: Text(
            loc.accountLabel,
            style: TextStyle(
              color: isDark
                  ? LuminaColors.darkTextSecondary
                  : LuminaColors.textSecondary,
            ),
          ),
          borderRadius: LuminaDimensions.borderRadiusMedium,
          items: [
            for (final a in accounts)
              DropdownMenuItem(
                value: a.id,
                child: Text(
                  a.localizedName(loc),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? LuminaColors.darkTextMain
                        : LuminaColors.textMain,
                  ),
                ),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
