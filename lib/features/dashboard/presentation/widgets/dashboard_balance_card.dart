import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_dimensions.dart';
import 'package:lumina/core/utils/money.dart';
import 'package:lumina/features/dashboard/domain/entities/spending_pace.dart';
import 'package:lumina/features/dashboard/presentation/widgets/streak_chip.dart';
import 'package:lumina/features/settings/presentation/cubits/currency_cubit.dart';
import 'package:lumina/l10n/app_localizations.dart';

/// Dashboard hero card. Answers, top to bottom:
/// 1. How much money do I have? (all accounts; never resets on the 1st)
/// 2. How did this month go? (result, income, expenses)
/// 3. How much can I spend today? (limit, daily allowance, pace)
class DashboardBalanceCard extends StatefulWidget {
  const DashboardBalanceCard({
    super.key,
    required this.accountsTotal,
    required this.monthNet,
    required this.income,
    required this.expenses,
    required this.pace,
    this.onAccountsTap,
    this.onIncomeTap,
    this.onExpenseTap,
    this.onLimitTap,
  });

  /// Sum of all account balances, or `null` when there are no accounts yet
  /// (then the month result is shown as the headline instead).
  final double? accountsTotal;
  final double monthNet;
  final double income;
  final double expenses;
  final SpendingPace pace;
  final VoidCallback? onAccountsTap;
  final VoidCallback? onIncomeTap;
  final VoidCallback? onExpenseTap;
  final VoidCallback? onLimitTap;

  @override
  State<DashboardBalanceCard> createState() => _DashboardBalanceCardState();
}

class _DashboardBalanceCardState extends State<DashboardBalanceCard> {
  static const _mask = '••••••';

  bool _hidden = false;

  void _toggleHidden() {
    HapticFeedback.lightImpact();
    setState(() => _hidden = !_hidden);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final symbol = context.select((CurrencyCubit c) => c.state.symbol);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBg = isDark ? LuminaColors.darkSurface : LuminaColors.cardMint;
    final cardBorder =
        isDark ? LuminaColors.darkBorder : LuminaColors.cardMintBorder;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;
    final chipBg =
        isDark ? LuminaColors.darkInputFill : const Color(0xA6FFFFFF);

    String money(double v) => Money.format(v, locale, symbol: symbol);
    String signed(double v) {
      if (v == 0) return money(0);
      return '${v > 0 ? '+' : '−'}${money(v.abs())}';
    }

    final hasAccounts = widget.accountsTotal != null;
    final headline = widget.accountsTotal ?? widget.monthNet;
    final isNegative = headline < 0;
    final headlineText = _hidden
        ? _mask
        : '${isNegative ? '−' : ''}${Money.format(headline.abs(), locale)}';

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: LuminaDimensions.paddingL,
        vertical: LuminaDimensions.paddingS,
      ),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: LuminaDimensions.borderRadiusLarge,
        border: Border.all(color: cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: LuminaColors.accent.withValues(alpha: isDark ? 0.16 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── 1. Money on accounts ─────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: _SectionLabel(
                      text: hasAccounts ? loc.totalOnAccounts : loc.pureBalance,
                      color: secondaryText,
                      onTap: hasAccounts ? widget.onAccountsTap : null,
                    ),
                  ),
                  IconButton(
                    tooltip: _hidden ? loc.showBalance : loc.hideBalance,
                    onPressed: _toggleHidden,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerRight,
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      size: 20,
                      color: secondaryText.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      headlineText,
                      style: TextStyle(
                        color: isNegative ? LuminaColors.error : mainText,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (!_hidden) ...[
                      const SizedBox(width: 6),
                      Text(
                        symbol,
                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (hasAccounts) ...[
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${loc.monthResult}  '),
                      TextSpan(
                        text: _hidden ? _mask : signed(widget.monthNet),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: widget.monthNet > 0
                              ? LuminaColors.success
                              : (widget.monthNet < 0
                                  ? LuminaColors.error
                                  : secondaryText),
                        ),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // ── 2. Month: income / expenses ─────────────────────────
              Row(
                children: [
                  Expanded(
                    child: _MiniStat(
                      title: loc.income,
                      amount: _hidden
                          ? _mask
                          : (widget.income == 0
                              ? money(0)
                              : '+${money(widget.income)}'),
                      icon: Icons.arrow_downward_rounded,
                      color: LuminaColors.success,
                      chipBg: chipBg,
                      borderColor: cardBorder,
                      titleColor: secondaryText,
                      amountColor: mainText,
                      onTap: widget.onIncomeTap,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MiniStat(
                      title: loc.expenses,
                      amount: _hidden
                          ? _mask
                          : (widget.expenses == 0
                              ? money(0)
                              : '−${money(widget.expenses)}'),
                      icon: Icons.arrow_upward_rounded,
                      color: LuminaColors.error,
                      chipBg: chipBg,
                      borderColor: cardBorder,
                      titleColor: secondaryText,
                      amountColor: mainText,
                      onTap: widget.onExpenseTap,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ── 3. Limit & daily allowance ──────────────────────────
              _LimitPanel(
                pace: widget.pace,
                hidden: _hidden,
                money: money,
                chipBg: chipBg,
                borderColor: cardBorder,
                mainText: mainText,
                secondaryText: secondaryText,
                isDark: isDark,
                onTap: widget.onLimitTap,
              ),
              // Streak only makes sense for the month we are living in.
              if (widget.pace.isCurrentMonth)
                StreakChip(limit: widget.pace.limit),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text, required this.color, this.onTap});

  final String text;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 3,
          height: 12,
          decoration: BoxDecoration(
            color: LuminaColors.accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: LuminaDimensions.paddingS),
        Flexible(
          child: Text(
            text.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ),
        if (onTap != null)
          Icon(Icons.chevron_right_rounded, size: 16, color: color),
      ],
    );

    if (onTap == null) {
      return Align(alignment: Alignment.centerLeft, child: label);
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap!();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: label,
        ),
      ),
    );
  }
}

class _LimitPanel extends StatelessWidget {
  const _LimitPanel({
    required this.pace,
    required this.hidden,
    required this.money,
    required this.chipBg,
    required this.borderColor,
    required this.mainText,
    required this.secondaryText,
    required this.isDark,
    this.onTap,
  });

  final SpendingPace pace;
  final bool hidden;
  final String Function(double) money;
  final Color chipBg;
  final Color borderColor;
  final Color mainText;
  final Color secondaryText;
  final bool isDark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final trackBg = isDark
        ? LuminaColors.darkBorder
        : LuminaColors.accent.withValues(alpha: 0.12);

    final Widget content;
    if (!pace.hasLimit) {
      content = Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: LuminaColors.accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.speed_rounded,
              size: 16,
              color: LuminaColors.accent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              loc.setLimitHint,
              style: TextStyle(
                color: mainText,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: secondaryText),
        ],
      );
    } else {
      final over = pace.isOverLimit;
      final accent = over
          ? LuminaColors.error
          : (pace.isAheadOfPlan ? LuminaColors.warning : LuminaColors.accent);

      // Headline of the panel depends on the situation.
      final String title;
      final String value;
      if (over) {
        title = loc.limitUsedUp;
        value = loc.budgetOver(money(pace.spent - pace.limit));
      } else if (pace.isCurrentMonth) {
        title = loc.safeToSpendToday;
        value = money(pace.safeToSpendToday);
      } else {
        title = loc.limitLeft;
        value = money(pace.remaining);
      }

      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: secondaryText,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hidden ? '••••' : value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: over ? LuminaColors.error : mainText,
                        fontSize: over ? 15 : 20,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              _LimitChip(
                label: '${loc.limit}: ${hidden ? '••••' : money(pace.limit)}',
              ),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: pace.ratio.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value,
                backgroundColor: trackBg,
                valueColor: AlwaysStoppedAnimation<Color>(accent),
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  hidden
                      ? '••••'
                      // Compact, so it fits next to "days left".
                      : '${money(pace.spent)} / ${money(pace.limit)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (pace.isCurrentMonth && !over)
                Text(
                  loc.daysLeftInMonth(pace.daysLeft),
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else
                Text(
                  '${(pace.ratio * 100).floor()}%',
                  style: TextStyle(
                    color: over ? LuminaColors.error : secondaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          if (pace.isAheadOfPlan && !over) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.trending_up_rounded,
                  size: 15,
                  color: LuminaColors.warning,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    loc.spendingFasterThanPlanned,
                    style: const TextStyle(
                      color: LuminaColors.warning,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      );
    }

    return Material(
      color: chipBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: pace.isOverLimit
              ? LuminaColors.error.withValues(alpha: 0.5)
              : borderColor.withValues(alpha: 0.7),
          width: 0.8,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: content,
        ),
      ),
    );
  }
}

class _LimitChip extends StatelessWidget {
  const _LimitChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    // accentDeep is unreadable on the dark card; use the light accent there.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? LuminaColors.darkAccent : LuminaColors.accentDeep;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: LuminaColors.accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 3),
          Icon(Icons.edit_rounded, size: 11, color: fg),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
    required this.chipBg,
    required this.borderColor,
    required this.titleColor,
    required this.amountColor,
    this.onTap,
  });

  final String title;
  final String amount;
  final IconData icon;
  final Color color;
  final Color chipBg;
  final Color borderColor;
  final Color titleColor;
  final Color amountColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: chipBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: borderColor.withValues(alpha: 0.7),
          width: 0.8,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap?.call();
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 14),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      amount,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: amountColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
