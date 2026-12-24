import 'package:flutter/material.dart';
import 'package:lumina/features/budgets/domain/usecases/check_budget_alerts_usecase.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lumina/core/database/hive_client.dart';
import 'package:lumina/core/di/injection_container.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/utils/money.dart';
import 'package:lumina/features/bank_sync/data/monobank_sync_service.dart';
import 'package:lumina/features/budgets/domain/entities/budget.dart';
import 'package:lumina/features/budgets/domain/repositories/budget_repository.dart';
import 'package:lumina/features/categories/data/models/custom_category_model.dart';
import 'package:lumina/features/categories/presentation/cubits/categories_cubit.dart';
import 'package:lumina/features/categories/presentation/cubits/categories_state.dart';
import 'package:lumina/features/goals/domain/entities/goal_expense.dart';
import 'package:lumina/features/goals/domain/repositories/goal_repository.dart';
import 'package:lumina/features/pro/presentation/pro_gate.dart';
import 'package:lumina/features/reminder/data/reminder_service.dart';
import 'package:lumina/features/reminder/presentation/reminder_settings_tile.dart';
import 'package:lumina/features/settings/presentation/cubits/currency_cubit.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_state.dart';
import 'package:lumina/l10n/app_localizations.dart';

/// Blocks under the balance card that appear only when they have something
/// to show: a newcomer sees a short, calm screen; budgets and goals show up
/// once the person creates them.
class DashboardExtras extends StatelessWidget {
  const DashboardExtras({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _MonobankPromoCard(),
        _ReminderPromptCard(),
        _BudgetsCard(),
        _GoalsCard(),
      ],
    );
  }
}

// ── Shared chrome ───────────────────────────────────────────────────────

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.onSeeAll,
    required this.child,
  });

  final String title;
  final VoidCallback onSeeAll;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Material(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onSeeAll();
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: mainText,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: onSeeAll,
                      child: Text(
                        loc.seeAll,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: child,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Monobank hint ───────────────────────────────────────────────────────

/// "Connect Monobank — purchases record themselves". Shown until Monobank
/// is connected or the person closes it once.
class _MonobankPromoCard extends StatefulWidget {
  const _MonobankPromoCard();

  static const _dismissedKey = 'dash_mono_hint_dismissed';

  @override
  State<_MonobankPromoCard> createState() => _MonobankPromoCardState();
}

class _MonobankPromoCardState extends State<_MonobankPromoCard> {
  final _service = sl<MonobankSyncService>();
  Box<dynamic> get _settings => Hive.box<dynamic>(HiveClient.settingsBox);
  bool _show = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    if (_settings.get(_MonobankPromoCard._dismissedKey) == true) return;
    final connected = await _service.isConnected();
    if (mounted && !connected) setState(() => _show = true);
  }

  Future<void> _dismiss() async {
    HapticFeedback.lightImpact();
    setState(() => _show = false);
    await _settings.put(_MonobankPromoCard._dismissedKey, true);
  }

  Future<void> _open() async {
    HapticFeedback.lightImpact();
    if (!await requirePro(context, ProFeature.monobank)) return;
    if (!mounted) return;
    await context.pushNamed('monobank');
    if (!mounted) return;
    if (await _service.isConnected() && mounted) {
      setState(() => _show = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;

    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      child: !_show
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Material(
                color: surface,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _open,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: LuminaColors.accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.sync_alt_rounded,
                            color: LuminaColors.accent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                loc.dashMonoTitle,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: mainText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                loc.dashMonoHint,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: loc.cancel,
                          onPressed: _dismiss,
                          icon: Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

// ── Budgets ─────────────────────────────────────────────────────────────

class _BudgetsCard extends StatefulWidget {
  const _BudgetsCard();

  static const _maxRows = 3;

  @override
  State<_BudgetsCard> createState() => _BudgetsCardState();
}

class _BudgetsCardState extends State<_BudgetsCard> {
  // One subscription per month, kept across rebuilds (a new stream on every
  // build would flash the card empty each time history changes).
  Stream<List<Budget>>? _stream;
  int? _month;
  int? _year;

  Stream<List<Budget>> _streamFor(int month, int year) {
    if (_stream == null || month != _month || year != _year) {
      _month = month;
      _year = year;
      _stream = sl<IBudgetRepository>()
          .watchBudgetsForMonth(month: month, year: year);
    }
    return _stream!;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryCubit, HistoryState>(
      buildWhen: (p, n) =>
          p.selectedMonth != n.selectedMonth ||
          p.selectedYear != n.selectedYear ||
          !identical(p.allRecords, n.allRecords),
      builder: (context, history) => StreamBuilder<List<Budget>>(
        stream: _streamFor(history.selectedMonth, history.selectedYear),
        builder: (context, snap) {
          final budgets = snap.data ?? const <Budget>[];
          if (budgets.isEmpty) return const SizedBox.shrink();
          return _buildCard(context, history, budgets);
        },
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    HistoryState history,
    List<Budget> budgets,
  ) {
    final loc = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final symbol = context.watch<CurrencyCubit>().state.symbol;
    final catState = context.watch<CategoriesCubit>().state;
    final categories = <String, CustomCategory>{
      if (catState is CategoriesLoaded)
        for (final c in catState.categories) c.id: c,
    };

    final spent = <String, double>{};
    for (final r in history.allRecords) {
      if (!r.isExpense) continue;
      if (r.date.year != history.selectedYear ||
          r.date.month != history.selectedMonth) {
        continue;
      }
      spent[r.category] = (spent[r.category] ?? 0) + r.price;
    }
    double ratio(Budget b) =>
        b.limitAmount <= 0 ? 0 : (spent[b.categoryId] ?? 0) / b.limitAmount;

    // Closest to the limit first: that is what needs attention.
    final rows = [...budgets]..sort((a, b) => ratio(b).compareTo(ratio(a)));

    return _Section(
      title: loc.categoryBudgets,
      onSeeAll: () async {
        if (!await requirePro(context, ProFeature.budgets)) return;
        if (context.mounted) context.pushNamed('budgets');
      },
      child: Column(
        children: [
          for (final b in rows.take(_BudgetsCard._maxRows))
            _BudgetRow(
              name:
                  categories[b.categoryId]?.localizedName(loc) ?? b.categoryId,
              icon: categories[b.categoryId]?.icon ?? Icons.category_rounded,
              iconColor: categories[b.categoryId]?.color ?? LuminaColors.accent,
              ratio: ratio(b),
              label: '${Money.format(spent[b.categoryId] ?? 0, locale)} / '
                  '${Money.format(b.limitAmount, locale, symbol: symbol)}',
            ),
        ],
      ),
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({
    required this.name,
    required this.icon,
    required this.iconColor,
    required this.ratio,
    required this.label,
  });

  final String name;
  final IconData icon;
  final Color iconColor;
  final double ratio;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;
    final track = isDark ? LuminaColors.darkInputFill : LuminaColors.inputFill;
    // Same colors as on the Budgets screen.
    final over = ratio > 1;
    final barColor = over
        ? LuminaColors.error
        : ratio >= CheckBudgetAlertsUseCase.warningShare
            ? LuminaColors.warning
            : LuminaColors.accent;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 14, color: mainText),
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: over ? LuminaColors.error : secondaryText,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: track,
              color: barColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Goals ───────────────────────────────────────────────────────────────

class _GoalsCard extends StatefulWidget {
  const _GoalsCard();

  static const _maxGoals = 3;

  @override
  State<_GoalsCard> createState() => _GoalsCardState();
}

class _GoalsCardState extends State<_GoalsCard> {
  final Stream<List<GoalExpense>> _goals = sl<IGoalRepository>().watchGoals();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return StreamBuilder<List<GoalExpense>>(
      stream: _goals,
      builder: (context, snap) {
        final goals = snap.data ?? const <GoalExpense>[];
        if (goals.isEmpty) return const SizedBox.shrink();
        // Unfinished goals first, closest to done at the front.
        final sorted = [...goals]..sort((a, b) {
            if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
            return b.progress.compareTo(a.progress);
          });
        return _Section(
          title: loc.goalsAndSavings,
          onSeeAll: () => context.pushNamed('goals'),
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                for (final g in sorted.take(_GoalsCard._maxGoals)) ...[
                  Expanded(child: _GoalTile(goal: g)),
                  const SizedBox(width: 8),
                ],
                for (var i = sorted.length; i < _GoalsCard._maxGoals; i++) ...[
                  const Expanded(child: SizedBox()),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({required this.goal});

  final GoalExpense goal;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;
    final color = Color(0xFF000000 | (goal.colorValue & 0xFFFFFF));
    final percent = (goal.progress * 100).floor();

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(goal.icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 6),
          SizedBox(
            // Two lines for every goal so the tiles stay aligned.
            height: 30,
            child: Text(
              goal.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1.2,
                color: secondaryText,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$percent%',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: mainText,
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: goal.progress,
              minHeight: 4,
              backgroundColor: color.withValues(alpha: 0.18),
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Evening reminder prompt ─────────────────────────────────────────────

/// Offered once, after the first record: off by default, the person
/// decides. Gone for good after "Turn on" or ✕.
class _ReminderPromptCard extends StatefulWidget {
  const _ReminderPromptCard();

  @override
  State<_ReminderPromptCard> createState() => _ReminderPromptCardState();
}

class _ReminderPromptCardState extends State<_ReminderPromptCard> {
  final _reminder = ReminderService.instance;
  late bool _dismissed = _reminder.promptDismissed;

  Future<void> _dismiss() async {
    HapticFeedback.lightImpact();
    setState(() => _dismissed = true);
    await _reminder.dismissPrompt();
  }

  Future<void> _enable() async {
    HapticFeedback.lightImpact();
    await enableReminder(context);
    if (mounted) setState(() => _dismissed = _reminder.promptDismissed);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;

    final hasRecords = context.select<HistoryCubit, bool>(
      (c) => c.state.allRecords.isNotEmpty,
    );

    return ValueListenableBuilder<ReminderConfig>(
      valueListenable: _reminder.config,
      builder: (context, config, _) {
        final show = !_dismissed && !config.enabled && hasRecords;
        return AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          child: !show
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Material(
                    color: surface,
                    borderRadius: BorderRadius.circular(20),
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 4, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color:
                                  LuminaColors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.notifications_active_outlined,
                              color: LuminaColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  loc.reminderPromptTitle,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: mainText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  loc.reminderPromptHint,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                FilledButton.tonal(
                                  onPressed: _enable,
                                  style: FilledButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  child: Text(loc.reminderPromptEnable),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: loc.cancel,
                            onPressed: _dismiss,
                            icon: Icon(
                              Icons.close_rounded,
                              size: 20,
                              color: secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
