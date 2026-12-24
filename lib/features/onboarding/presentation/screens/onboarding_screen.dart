import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lumina/core/enums/app_currency.dart';
import 'package:lumina/core/theme/lumina_input_border.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/utils/money.dart';
import 'package:lumina/features/accounts/domain/entities/account.dart';
import 'package:lumina/features/accounts/presentation/cubits/account_cubit.dart';
import 'package:lumina/features/onboarding/data/onboarding_store.dart';
import 'package:lumina/features/settings/presentation/cubits/currency_cubit.dart';
import 'package:lumina/features/settings/presentation/cubits/language_cubit.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';
import 'package:lumina/l10n/app_localizations.dart';
import 'package:lumina/core/utils/money_length_formatter.dart';

/// First run: welcome + language → balances + currency → monthly limit.
/// Every step can be skipped; nothing is required to start using the app.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _steps = 3;
  static const _cardId = 'acc_card';
  static const _cashId = 'acc_cash';

  final _pages = PageController();
  final _card = TextEditingController();
  final _cash = TextEditingController();
  final _limit = TextEditingController();
  int _step = 0;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    // Live "≈ per day" preview.
    _limit.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _pages.dispose();
    _card.dispose();
    _cash.dispose();
    _limit.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();
    setState(() => _step = step);
    _pages.animateToPage(
      step,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _next() {
    if (_step < _steps - 1) {
      _goTo(_step + 1);
    } else {
      _finish();
    }
  }

  Future<void> _finish({bool skipLimit = false}) async {
    if (_finishing) return;
    setState(() => _finishing = true);
    HapticFeedback.mediumImpact();
    final loc = AppLocalizations.of(context)!;
    final accounts = context.read<AccountCubit>();
    final history = context.read<HistoryCubit>();

    try {
      await _saveAccount(accounts, _cardId, loc.accountNameCard, _card.text,
          'credit_card', 0xFF1C1C1E);
      await _saveAccount(accounts, _cashId, loc.accountNameCash, _cash.text,
          'payments', 0xFFD97706);
      final limit = skipLimit ? null : Money.parse(_limit.text);
      if (limit != null && limit > 0) history.updateBudgetLimit(limit);
    } catch (e) {
      // Settings can always be fixed later; never trap the user here.
      debugPrint('Onboarding save failed: $e');
    }

    await OnboardingStore.markCompleted();
    if (mounted) context.go('/dashboard');
  }

  /// Gives the default accounts a localized name and the entered balance.
  Future<void> _saveAccount(
    AccountCubit cubit,
    String id,
    String name,
    String rawBalance,
    String iconCode,
    int color,
  ) async {
    final balance = Money.parse(rawBalance) ?? 0;
    final existing = cubit.state.accounts.where((a) => a.id == id).firstOrNull;
    if (existing != null) {
      await cubit.updateAccount(
        existing.copyWith(name: name, balance: balance),
      );
    } else if (balance != 0) {
      await cubit.addAccount(
        Account(
          id: id,
          name: name,
          balance: balance,
          iconCode: iconCode,
          colorValue: color,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? LuminaColors.darkBackground : LuminaColors.background;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Row(
                children: [
                  if (_step > 0)
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      iconSize: 18,
                      onPressed: () => _goTo(_step - 1),
                    )
                  else
                    const SizedBox(width: 48),
                  Expanded(child: _ProgressDots(step: _step, count: _steps)),
                  if (_step > 0)
                    TextButton(
                      onPressed: _finishing
                          ? null
                          : (_step == _steps - 1
                              ? () => _finish(skipLimit: true)
                              : _next),
                      child: Text(
                        loc.onbSkip,
                        style: TextStyle(color: secondaryText),
                      ),
                    )
                  else
                    const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  const _WelcomeStep(),
                  _BalanceStep(card: _card, cash: _cash),
                  _LimitStep(controller: _limit),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: _finishing ? null : _next,
                  style: FilledButton.styleFrom(
                    backgroundColor: LuminaColors.accent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _finishing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _step == 0
                              ? loc.onbStart
                              : (_step == _steps - 1 ? loc.done : loc.onbNext),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.step, required this.count});

  final int step;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == step ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i <= step
                  ? LuminaColors.accent
                  : LuminaColors.accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}

// ── Step 1: welcome + language ───────────────────────────────────────────

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep();

  static const _languages = [
    ('uk', 'Українська'),
    ('ru', 'Русский'),
    ('en', 'English'),
  ];

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final current = context.watch<LanguageCubit>().state.languageCode;

    return _StepScroll(
      children: [
        const SizedBox(height: 12),
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: LuminaColors.accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.account_balance_wallet_rounded,
              size: 46,
              color: LuminaColors.accent,
            ),
          ),
        ),
        const SizedBox(height: 24),
        _Title(loc.onbWelcomeTitle, center: true),
        const SizedBox(height: 10),
        _Subtitle(loc.onbWelcomeSubtitle, center: true),
        const SizedBox(height: 28),
        _Feature(Icons.today_rounded, loc.onbFeatureDaily),
        _Feature(Icons.bolt_rounded, loc.onbFeatureFast),
        _Feature(Icons.lock_outline_rounded, loc.onbFeaturePrivate),
        const SizedBox(height: 24),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (code, name) in _languages)
              ChoiceChip(
                label: Text(name),
                selected: current == code,
                showCheckmark: false,
                selectedColor: LuminaColors.accent.withValues(alpha: 0.15),
                labelStyle: TextStyle(
                  fontWeight:
                      current == code ? FontWeight.w700 : FontWeight.w500,
                  color: current == code ? LuminaColors.accentDeep : null,
                ),
                onSelected: (_) {
                  HapticFeedback.selectionClick();
                  context.read<LanguageCubit>().changeLanguage(code);
                },
              ),
          ],
        ),
      ],
    );
  }
}

// ── Step 2: currency + starting balances ─────────────────────────────────

class _BalanceStep extends StatelessWidget {
  const _BalanceStep({required this.card, required this.cash});

  final TextEditingController card;
  final TextEditingController cash;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final currency = context.watch<CurrencyCubit>().state;

    return _StepScroll(
      children: [
        _Title(loc.onbBalanceTitle),
        const SizedBox(height: 8),
        _Subtitle(loc.onbBalanceSubtitle),
        const SizedBox(height: 24),
        _Label(loc.onbCurrency),
        const SizedBox(height: 8),
        SegmentedButton<AppCurrency>(
          segments: [
            for (final c in AppCurrency.values)
              ButtonSegment(
                value: c,
                label: Text('${c.symbol}  ${c.name.toUpperCase()}'),
              ),
          ],
          selected: {currency},
          showSelectedIcon: false,
          onSelectionChanged: (s) {
            HapticFeedback.selectionClick();
            context.read<CurrencyCubit>().changeCurrency(s.first);
          },
        ),
        const SizedBox(height: 20),
        _AmountField(
          controller: card,
          label: loc.accountNameCard,
          icon: Icons.credit_card_rounded,
          symbol: currency.symbol,
        ),
        const SizedBox(height: 12),
        _AmountField(
          controller: cash,
          label: loc.accountNameCash,
          icon: Icons.payments_rounded,
          symbol: currency.symbol,
        ),
      ],
    );
  }
}

// ── Step 3: monthly limit ────────────────────────────────────────────────

class _LimitStep extends StatelessWidget {
  const _LimitStep({required this.controller});

  final TextEditingController controller;

  static List<int> _suggestions(AppCurrency c) => switch (c) {
        AppCurrency.uah => const [10000, 20000, 30000],
        _ => const [500, 1000, 2000],
      };

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final currency = context.watch<CurrencyCubit>().state;
    final limit = Money.parse(controller.text) ?? 0;
    final now = DateTime.now();
    // Same rule as the dashboard: the limit is spread over the days left
    // in this month (today included), so both screens show the same number.
    final daysLeft = DateTime(now.year, now.month + 1, 0).day - now.day + 1;

    return _StepScroll(
      children: [
        _Title(loc.onbLimitTitle),
        const SizedBox(height: 8),
        _Subtitle(loc.onbLimitSubtitle),
        const SizedBox(height: 24),
        _AmountField(
          controller: controller,
          label: loc.monthlyLimit,
          icon: Icons.speed_rounded,
          symbol: currency.symbol,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final v in _suggestions(currency))
              ActionChip(
                label: Text(
                  Money.format(v.toDouble(), locale, symbol: currency.symbol),
                ),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  controller.text = Money.forInput(v.toDouble());
                },
              ),
          ],
        ),
        const SizedBox(height: 20),
        AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: limit > 0 ? 1 : 0,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: LuminaColors.accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.today_rounded, color: LuminaColors.accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    loc.onbPerDay(
                      Money.format(
                        (limit / daysLeft).floorToDouble(),
                        locale,
                        symbol: currency.symbol,
                      ),
                    ),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: LuminaColors.accentDeep,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Shared pieces ────────────────────────────────────────────────────────

class _StepScroll extends StatelessWidget {
  const _StepScroll({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text, {this.center = false});

  final String text;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      text,
      textAlign: center ? TextAlign.center : TextAlign.start,
      style: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 1.2,
        letterSpacing: -0.3,
        color: isDark ? LuminaColors.darkTextMain : LuminaColors.textMain,
      ),
    );
  }
}

class _Subtitle extends StatelessWidget {
  const _Subtitle(this.text, {this.center = false});

  final String text;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      text,
      textAlign: center ? TextAlign.center : TextAlign.start,
      style: TextStyle(
        fontSize: 15,
        height: 1.4,
        color: isDark
            ? LuminaColors.darkTextSecondary
            : LuminaColors.textSecondary,
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: isDark
            ? LuminaColors.darkTextSecondary
            : LuminaColors.textSecondary,
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: LuminaColors.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: LuminaColors.accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color:
                    isDark ? LuminaColors.darkTextMain : LuminaColors.textMain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountField extends StatelessWidget {
  const _AmountField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.symbol,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
        const MoneyLengthFormatter(),
        LengthLimitingTextInputFormatter(14),
      ],
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: '0',
        // Show "0" right away, not only after a tap: an empty box reads
        // as "required", a "0" reads as "fine to leave".
        floatingLabelBehavior: FloatingLabelBehavior.always,
        prefixIcon: Icon(icon, color: LuminaColors.accent),
        suffixText: symbol,
        filled: true,
        fillColor: isDark ? LuminaColors.darkSurface : LuminaColors.surface,
        border: LuminaInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
