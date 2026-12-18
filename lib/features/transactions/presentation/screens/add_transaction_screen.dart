import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lumina/core/di/injection_container.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_dimensions.dart';
import 'package:lumina/core/utils/money.dart';
import 'package:lumina/core/widgets/lumina_snack_bar.dart';
import 'package:lumina/features/accounts/domain/entities/account.dart';
import 'package:lumina/features/accounts/presentation/cubits/account_cubit.dart';
import 'package:lumina/features/accounts/presentation/cubits/account_state.dart';
import 'package:lumina/features/budgets/domain/entities/budget.dart';
import 'package:lumina/features/budgets/domain/repositories/budget_repository.dart';
import 'package:lumina/features/budgets/domain/usecases/check_budget_alerts_usecase.dart';
import 'package:lumina/features/categories/data/models/custom_category_model.dart';
import 'package:lumina/features/categories/domain/entities/category_entity.dart';
import 'package:lumina/features/categories/presentation/cubits/categories_cubit.dart';
import 'package:lumina/features/categories/presentation/cubits/categories_state.dart';
import 'package:lumina/features/categories/presentation/widgets/category_selector.dart';
import 'package:lumina/features/dashboard/domain/usecases/calculate_spending_pace_usecase.dart';
import 'package:lumina/features/pro/presentation/pro_gate.dart';
import 'package:lumina/features/receipts/presentation/screens/confirm_receipt_screen.dart';
import 'package:lumina/features/receipts/presentation/widgets/scan_receipt_sheet.dart';
import 'package:lumina/features/settings/presentation/cubits/currency_cubit.dart';
import 'package:lumina/features/transactions/domain/entities/history_expense.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';
import 'package:lumina/features/transactions/presentation/widgets/quick_add/air_keyboard.dart';
import 'package:lumina/features/transactions/presentation/widgets/quick_add/amount_display.dart';
import 'package:lumina/features/transactions/presentation/widgets/quick_add/note_input_field.dart';
import 'package:lumina/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({
    super.key,
    this.initialName,
    this.initialPrice,
    this.editingId,
  });

  final String? initialName;
  final double? initialPrice;
  final String? editingId;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  static const _uuid = Uuid();
  static const _checkBudgetAlerts = CheckBudgetAlertsUseCase();

  late final TextEditingController _noteController;

  String _amount = '0';
  CustomCategory? _selectedCategory;
  String? _pendingCategoryId;
  String? _selectedAccountId;
  String? _selectedTargetAccountId;
  HistoryExpense? _editing;
  DateTime _selectedDate = DateTime.now();
  bool _didInitialize = false;
  bool _isSubmitting = false;
  List<String> _recentCategoryIds = const [];

  bool get _isEditing => _editing != null;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitialize) return;
    _didInitialize = true;

    _recentCategoryIds = _recentCategories(
      context.read<HistoryCubit>().state.allRecords,
    );

    final id = widget.editingId;
    if (id != null) {
      _editing = context
          .read<HistoryCubit>()
          .state
          .allRecords
          .where((r) => r.id == id)
          .firstOrNull;
    }

    final editing = _editing;
    if (editing != null) {
      _amount = _formatAmount(editing.price);
      _noteController.text = editing.productName;
      _selectedDate = editing.date;
      _selectedAccountId = editing.accountId;
      _selectedTargetAccountId = editing.targetAccountId;
      _pendingCategoryId = editing.category;
    } else {
      _amount = _formatAmount(widget.initialPrice ?? 0);
      _noteController.text = widget.initialName ?? '';
    }

    _ensureAccounts(context.read<AccountCubit>().state);
    _resolveCategory(context.read<CategoriesCubit>().state);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  /// Category budgets for the month of [date]; never blocks saving.
  Future<List<Budget>> _budgetsFor(DateTime date) async {
    try {
      return await sl<IBudgetRepository>().getBudgetsForMonth(
        month: date.month,
        year: date.year,
      );
    } catch (e) {
      debugPrint('Budget alerts skipped: $e');
      return const [];
    }
  }

  /// Distinct category ids from the latest records, newest first.
  static List<String> _recentCategories(List<HistoryExpense> records) {
    const lookBack = 60;
    final seen = <String>{};
    final result = <String>[];
    for (final r in records.take(lookBack)) {
      if (r.category.isNotEmpty && seen.add(r.category)) result.add(r.category);
    }
    return result;
  }

  void _setDay(DateTime day) {
    HapticFeedback.selectionClick();
    setState(() => _selectedDate = _withTime(day));
  }

  String _formatAmount(double price) {
    if (price <= 0) return '0';
    return Money.forInput(price);
  }

  void _ensureAccounts(AccountState state) {
    final accounts = state.accounts;
    if (accounts.isEmpty) {
      _selectedAccountId = null;
      _selectedTargetAccountId = null;
      return;
    }

    final exists = _selectedAccountId != null &&
        accounts.any((a) => a.id == _selectedAccountId);
    if (!exists) {
      _selectedAccountId = accounts.first.id;
    }
    _fixTarget(accounts);
  }

  void _fixTarget(List<Account> accounts) {
    final isTransfer = _selectedCategory?.type == CategoryEntity.typeTransfer;
    if (!isTransfer && _selectedTargetAccountId == null) return;

    final valid = _selectedTargetAccountId != null &&
        _selectedTargetAccountId != _selectedAccountId &&
        accounts.any((a) => a.id == _selectedTargetAccountId);
    if (valid) return;

    final other = accounts.where((a) => a.id != _selectedAccountId);
    _selectedTargetAccountId = other.isEmpty ? null : other.first.id;
  }

  void _resolveCategory(CategoriesState state) {
    final pending = _pendingCategoryId;
    if (pending == null || state is! CategoriesLoaded) return;

    final found = state.categories.where((c) => c.id == pending).firstOrNull;
    if (found == null) return;

    _selectedCategory = found;
    _pendingCategoryId = null;

    final loc = AppLocalizations.of(context);
    if (loc != null && _noteController.text == found.localizedName(loc)) {
      _noteController.clear();
    }
    _fixTarget(context.read<AccountCubit>().state.accounts);
  }

  void _onKeyPress(String value) {
    setState(() {
      if (value == 'C') {
        _amount = '0';
        return;
      }
      if (value == '⌫') {
        _amount =
            _amount.length > 1 ? _amount.substring(0, _amount.length - 1) : '0';
        return;
      }
      if (value == '.') {
        if (!_amount.contains('.')) _amount += '.';
        return;
      }
      if (_amount == '0') {
        _amount = value;
        return;
      }
      final parts = _amount.split('.');
      if (parts.length == 2 && parts[1].length >= 2) return;
      if (_amount.replaceAll('.', '').length >= 9) return;
      _amount += value;
    });
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  DateTime _withTime(DateTime day) {
    final original = _editing?.date;
    if (original != null && _isSameDay(day, original)) return original;
    final now = DateTime.now();
    if (_isSameDay(day, now)) return now;
    return DateTime(day.year, day.month, day.day);
  }

  Future<void> _pickDate() async {
    HapticFeedback.lightImpact();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: isDark ? LuminaColors.darkSurface : LuminaColors.surface,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(LuminaDimensions.radiusLarge),
        ),
      ),
      builder: (_) => _DatePickerSheet(initial: _selectedDate),
    );
    if (picked == null || !mounted) return;
    setState(() => _selectedDate = _withTime(picked));
  }

  Future<void> _scanReceipt() async {
    HapticFeedback.lightImpact();
    if (!await requirePro(context, ProFeature.receipts)) return;
    if (!mounted) return;
    final loc = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final receipt = await ScanReceiptSheet.pick(context);
    if (!mounted || receipt == null) return;

    if (receipt.amount <= 0 && receipt.lines.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(loc.scanNothingFound)));
      return;
    }

    final saved = await navigator.push<bool>(
      MaterialPageRoute(
        builder: (_) => ConfirmReceiptScreen(receipt: receipt),
        fullscreenDialog: true,
      ),
    );
    if (saved == true && mounted) context.pop();
  }

  Future<void> _save() async {
    if (_isSubmitting) return;
    final loc = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);

    final accountId = _selectedAccountId;
    if (accountId == null) {
      messenger.showSnackBar(SnackBar(content: Text(loc.noAccounts)));
      return;
    }

    final category = _selectedCategory;
    if (category == null) return;

    final cubit = context.read<HistoryCubit>();
    final locale = Localizations.localeOf(context).toString();
    final symbol = context.read<CurrencyCubit>().state.symbol;
    final amount = double.tryParse(_amount) ?? 0;
    if (amount <= 0) {
      messenger.showSnackBar(SnackBar(content: Text(loc.amountRequired)));
      return;
    }

    final isTransfer = category.type == CategoryEntity.typeTransfer;
    if (isTransfer &&
        (_selectedTargetAccountId == null ||
            _selectedTargetAccountId == accountId)) {
      return;
    }

    setState(() => _isSubmitting = true);
    HapticFeedback.mediumImpact();

    final note = _noteController.text.trim();
    final entity = HistoryExpense(
      id: _editing?.id ?? _uuid.v4(),
      date: _selectedDate,
      productName: note.isNotEmpty ? note : category.localizedName(loc),
      price: amount,
      category: category.id,
      type: category.type,
      isSynced: false,
      accountId: accountId,
      targetAccountId: isTransfer ? _selectedTargetAccountId : null,
    );

    final wasEditing = _isEditing;
    // Thresholds are evaluated against the data *before* saving, so the
    // crossing moment is detected exactly once.
    final alerts = _checkBudgetAlerts(
      records: cubit.state.allRecords,
      saved: entity,
      monthlyLimit: cubit.state.budgetLimit,
      categoryBudgets: await _budgetsFor(entity.date),
    );
    if (!mounted) return;
    try {
      if (wasEditing) {
        await cubit.updateRecord(entity);
      } else {
        await cubit.addRecord(entity);
      }
      if (!mounted) return;
      context.pop();

      final alert = alerts.isEmpty ? null : alerts.first;
      if (alert != null) {
        final reached = alert.level == BudgetAlertLevel.reached;
        final String alertText;
        if (alert.isMonthlyLimit) {
          alertText = reached
              ? loc.budgetAlertMonthlyReached
              : loc.budgetAlertMonthlyWarning('${alert.percent}');
        } else {
          final name = category.localizedName(loc);
          alertText = reached
              ? loc.budgetAlertCategoryReached(name)
              : loc.budgetAlertCategoryWarning(name, '${alert.percent}');
        }
        HapticFeedback.heavyImpact();
        LuminaSnackBar.show(
          messenger,
          icon: reached
              ? Icons.error_outline_rounded
              : Icons.warning_amber_rounded,
          iconColor: reached ? LuminaColors.error : LuminaColors.warning,
          message: alertText,
          detail: wasEditing
              ? null
              : loc.transactionAdded(
                  '${category.localizedName(loc)} · '
                  '−${Money.format(amount, locale, symbol: symbol)}',
                ),
          actionLabel: wasEditing ? null : loc.undo,
          onAction: wasEditing ? null : () => cubit.removeRecord(entity.id),
          duration: const Duration(seconds: 6),
        );
      } else if (!wasEditing) {
        final sign = switch (category.type) {
          CategoryEntity.typeExpense => '−',
          CategoryEntity.typeIncome => '+',
          _ => '',
        };
        final details = '${category.localizedName(loc)} · '
            '$sign${Money.format(amount, locale, symbol: symbol)}';
        LuminaSnackBar.show(
          messenger,
          icon: Icons.check_circle_rounded,
          message: loc.transactionAdded(details),
          actionLabel: loc.undo,
          onAction: () => cubit.removeRecord(entity.id),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      messenger.showSnackBar(SnackBar(content: Text(loc.saveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor =
        isDark ? LuminaColors.darkBackground : LuminaColors.background;
    final surfaceColor =
        isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;

    final isLoading = context.select(
      (HistoryCubit cubit) => cubit.state.isLoading,
    );
    final accounts = context.watch<AccountCubit>().state.accounts;

    final parsedAmount = double.tryParse(_amount) ?? 0;
    final isTransfer = _selectedCategory?.type == CategoryEntity.typeTransfer;
    final validAccounts = _selectedAccountId != null &&
        (!isTransfer ||
            (_selectedTargetAccountId != null &&
                _selectedTargetAccountId != _selectedAccountId));

    final canSave = !_isSubmitting &&
        !isLoading &&
        _selectedCategory != null &&
        parsedAmount > 0 &&
        validAccounts;

    return MultiBlocListener(
      listeners: [
        BlocListener<AccountCubit, AccountState>(
          listener: (_, state) => setState(() => _ensureAccounts(state)),
        ),
        BlocListener<CategoriesCubit, CategoriesState>(
          listener: (_, state) => setState(() => _resolveCategory(state)),
        ),
      ],
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: bgColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          title: _isEditing ? Text(loc.change) : null,
          leading: Center(
            child: Semantics(
              button: true,
              label: loc.cancel,
              child: Material(
                color: surfaceColor,
                shape: const CircleBorder(),
                elevation: 1,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => context.pop(),
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: mainText,
                    ),
                  ),
                ),
              ),
            ),
          ),
          actions: [
            if (!_isEditing)
              IconButton(
                tooltip: loc.scanReceipt,
                onPressed: _isSubmitting ? null : _scanReceipt,
                icon: const Icon(
                  Icons.document_scanner_rounded,
                  color: LuminaColors.primary,
                ),
              ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Type tabs → amount → categories, top to bottom: the order
              // in which people think about a purchase.
              Expanded(
                child: CategorySelector(
                  selectedCategory: _selectedCategory,
                  recentCategoryIds: _recentCategoryIds,
                  onSelected: (cat) => setState(() {
                    _selectedCategory = cat;
                    _pendingCategoryId = null;
                    _fixTarget(accounts);
                  }),
                  middle: Column(
                    children: [
                      AmountDisplay(
                        amount: _amount,
                        alignment: Alignment.center,
                      ),
                      _TodayHint(text: _todayHint(loc, locale, parsedAmount)),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              _MetaRow(
                date: _DateChips(
                  selected: _selectedDate,
                  locale: locale,
                  onSelect: _setDay,
                  onPickOther: _pickDate,
                ),
                accountLabel: _accountLabel(loc, accounts, isTransfer),
                accountNeedsAttention: !validAccounts,
                hasNote: _noteController.text.trim().isNotEmpty,
                onAccount: () => _openAccountSheet(accounts),
                onNote: _openNoteSheet,
              ),
              AirKeyboard(onKeyPress: _onKeyPress),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: LuminaColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    // Always tappable: a missing amount or account gets a
                    // clear message instead of a silently disabled button.
                    onPressed: _isSubmitting || isLoading
                        ? null
                        : () {
                            if (!validAccounts && accounts.isNotEmpty) {
                              _openAccountSheet(accounts);
                              return;
                            }
                            if (!canSave && parsedAmount <= 0) {
                              HapticFeedback.heavyImpact();
                            }
                            _save();
                          },
                    icon: _isSubmitting || isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_rounded),
                    label: Text(
                      loc.save,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// "Можна сьогодні після: 1 048 ₴" — how this expense changes today's
  /// allowance. Only for expenses in the current month with a limit set.
  String? _todayHint(AppLocalizations loc, String locale, double amount) {
    final category = _selectedCategory;
    if (category == null || category.type != CategoryEntity.typeExpense) {
      return null;
    }
    final state = context.read<HistoryCubit>().state;
    final limit = state.budgetLimit;
    final now = DateTime.now();
    if (limit <= 0 ||
        _selectedDate.year != now.year ||
        _selectedDate.month != now.month) {
      return null;
    }

    var spent = 0.0;
    var spentToday = 0.0;
    for (final r in state.allRecords) {
      if (!r.isExpense || r.id == _editing?.id) continue;
      if (r.date.year != now.year || r.date.month != now.month) continue;
      spent += r.price;
      if (_isSameDay(r.date, now)) spentToday += r.price;
    }
    spent += amount;
    if (_isSameDay(_selectedDate, now)) spentToday += amount;

    final pace = const CalculateSpendingPaceUseCase()(
      limit: limit,
      spent: spent,
      year: now.year,
      month: now.month,
      now: now,
      spentToday: spentToday,
    );
    if (amount > 0 && pace.safeToSpendToday <= 0) {
      return loc.addTodayLimitReached;
    }
    final symbol = context.read<CurrencyCubit>().state.symbol;
    return loc.addTodayAfter(
      Money.format(pace.safeToSpendToday, locale, symbol: symbol),
    );
  }

  String _accountLabel(
    AppLocalizations loc,
    List<Account> accounts,
    bool isTransfer,
  ) {
    String nameOf(String? id) {
      final acc = accounts.where((a) => a.id == id).firstOrNull;
      return acc?.localizedName(loc) ?? loc.accountLabel;
    }

    if (accounts.isEmpty) return loc.accountLabel;
    if (!isTransfer) return nameOf(_selectedAccountId);
    return '${nameOf(_selectedAccountId)} → '
        '${_selectedTargetAccountId == null ? '…' : nameOf(_selectedTargetAccountId)}';
  }

  Future<void> _openAccountSheet(List<Account> accounts) async {
    HapticFeedback.lightImpact();
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor =
        isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final borderColor = isDark ? LuminaColors.darkBorder : LuminaColors.border;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;
    final isTransfer = _selectedCategory?.type == CategoryEntity.typeTransfer;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor:
          isDark ? LuminaColors.darkBackground : LuminaColors.background,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(LuminaDimensions.radiusLarge),
        ),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheet) {
          void update(VoidCallback fn) {
            setState(fn);
            setSheet(() {});
          }

          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  loc.accountLabel,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: mainText,
                  ),
                ),
                const SizedBox(height: 16),
                if (accounts.isEmpty)
                  _NoAccountsHint(
                    surfaceColor: surfaceColor,
                    borderColor: borderColor,
                    secondaryText: secondaryText,
                    onCreate: () {
                      Navigator.of(sheetContext).pop();
                      context.push('/accounts');
                    },
                  )
                else ...[
                  _AccountDropdown(
                    hint: loc.accountLabel,
                    value: _selectedAccountId,
                    accounts: accounts,
                    surfaceColor: surfaceColor,
                    borderColor: borderColor,
                    mainText: mainText,
                    onChanged: (id) => update(() {
                      _selectedAccountId = id;
                      _fixTarget(accounts);
                    }),
                  ),
                  if (isTransfer) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Icon(
                        Icons.arrow_downward_rounded,
                        color: secondaryText,
                      ),
                    ),
                    _AccountDropdown(
                      hint: loc.targetAccountLabel,
                      value: _selectedTargetAccountId,
                      accounts: accounts
                          .where((a) => a.id != _selectedAccountId)
                          .toList(),
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                      mainText: mainText,
                      onChanged: (id) =>
                          update(() => _selectedTargetAccountId = id),
                    ),
                  ],
                ],
                const SizedBox(height: 20),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: LuminaColors.primary,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: Text(loc.done),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openNoteSheet() async {
    HapticFeedback.lightImpact();
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor:
          isDark ? LuminaColors.darkBackground : LuminaColors.background,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(LuminaDimensions.radiusLarge),
        ),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          top: 16,
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NoteInputField(controller: _noteController, autofocus: true),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: LuminaColors.primary,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: Text(loc.done),
              ),
            ),
          ],
        ),
      ),
    );
    if (mounted) setState(() {});
  }
}

/// One quiet line under the amount: today's allowance after this expense.
class _TodayHint extends StatelessWidget {
  const _TodayHint({required this.text});

  final String? text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: Text(
        text ?? '',
        key: ValueKey(text),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: secondaryText,
        ),
      ),
    );
  }
}

/// Date chips on the left, account and note on the right: details that
/// rarely change sit in one small row instead of a separate tab.
class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.date,
    required this.accountLabel,
    required this.accountNeedsAttention,
    required this.hasNote,
    required this.onAccount,
    required this.onNote,
  });

  final Widget date;
  final String accountLabel;
  final bool accountNeedsAttention;
  final bool hasNote;
  final VoidCallback onAccount;
  final VoidCallback onNote;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    // The note button stays pinned on the right; dates and the account
    // (long in transfer mode: "Картка → Готівка") scroll if they don't fit.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  date,
                  const SizedBox(width: 6),
                  _DateChip(
                    label: accountLabel,
                    icon: Icons.account_balance_wallet_outlined,
                    tooltip: loc.accountLabel,
                    selected: accountNeedsAttention,
                    onTap: onAccount,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          _DateChip(
            icon: hasNote ? Icons.edit_note_rounded : Icons.edit_outlined,
            tooltip: loc.addNote,
            selected: hasNote,
            onTap: onNote,
          ),
        ],
      ),
    );
  }
}

class _NoAccountsHint extends StatelessWidget {
  const _NoAccountsHint({
    required this.surfaceColor,
    required this.borderColor,
    required this.secondaryText,
    required this.onCreate,
  });

  final Color surfaceColor;
  final Color borderColor;
  final Color secondaryText;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: LuminaDimensions.borderRadiusMedium,
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              loc.noAccounts,
              style: TextStyle(fontSize: 13, color: secondaryText),
            ),
          ),
          TextButton(onPressed: onCreate, child: Text(loc.newAccount)),
        ],
      ),
    );
  }
}

class _AccountDropdown extends StatelessWidget {
  const _AccountDropdown({
    required this.hint,
    required this.value,
    required this.accounts,
    required this.surfaceColor,
    required this.borderColor,
    required this.mainText,
    required this.onChanged,
  });

  final String hint;
  final String? value;
  final List<Account> accounts;
  final Color surfaceColor;
  final Color borderColor;
  final Color mainText;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final resolved =
        accounts.any((a) => a.id == value) ? value : accounts.firstOrNull?.id;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: LuminaDimensions.borderRadiusMedium,
        border: Border.all(color: borderColor),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: resolved,
          isExpanded: true,
          dropdownColor: surfaceColor,
          hint: Text(hint),
          items: [
            for (final a in accounts)
              DropdownMenuItem(
                value: a.id,
                child: Text(
                  a.localizedName(loc),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: mainText,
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

class _DatePickerSheet extends StatelessWidget {
  const _DatePickerSheet({required this.initial});

  final DateTime initial;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final first = DateTime(2000);
    final last = DateTime(now.year, now.month, now.day);
    var safeInitial = DateUtils.dateOnly(initial);
    if (safeInitial.isBefore(first)) safeInitial = first;
    if (safeInitial.isAfter(last)) safeInitial = last;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: CalendarDatePicker(
          initialDate: safeInitial,
          firstDate: first,
          lastDate: last,
          onDateChanged: (picked) => Navigator.of(context).pop(picked),
        ),
      ),
    );
  }
}

/// "Today · Yesterday · 📅" right under the amount: most records are for
/// today or yesterday, so the date never needs a trip to a picker.
class _DateChips extends StatelessWidget {
  const _DateChips({
    required this.selected,
    required this.locale,
    required this.onSelect,
    required this.onPickOther,
  });

  final DateTime selected;
  final String locale;
  final ValueChanged<DateTime> onSelect;
  final VoidCallback onPickOther;

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);

    final isToday = _sameDay(selected, today);
    final isYesterday = _sameDay(selected, yesterday);
    final isOther = !isToday && !isYesterday;
    final otherLabel = isOther
        ? (selected.year == now.year
            ? DateFormat.MMMd(locale).format(selected)
            : DateFormat.yMMMd(locale).format(selected))
        : null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _DateChip(
          label: loc.today,
          selected: isToday,
          onTap: () => onSelect(today),
        ),
        const SizedBox(width: 6),
        _DateChip(
          label: loc.yesterday,
          selected: isYesterday,
          onTap: () => onSelect(yesterday),
        ),
        const SizedBox(width: 6),
        _DateChip(
          label: otherLabel,
          icon: Icons.calendar_today_rounded,
          tooltip: loc.transactionDate,
          selected: isOther,
          onTap: onPickOther,
        ),
      ],
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.selected,
    required this.onTap,
    this.label,
    this.icon,
    this.tooltip,
  });

  final String? label;
  final IconData? icon;
  final String? tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final idleBg = isDark ? LuminaColors.darkInputFill : LuminaColors.inputFill;
    final idleText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;
    final fg = selected ? Colors.white : idleText;

    final chip = Material(
      color: selected ? LuminaColors.accent : idleBg,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: label == null ? 10 : 14,
            vertical: 8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) Icon(icon, size: 15, color: fg),
              if (icon != null && label != null) const SizedBox(width: 6),
              if (label != null)
                Text(
                  label!,
                  style: TextStyle(
                    color: fg,
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return tooltip == null ? chip : Tooltip(message: tooltip!, child: chip);
  }
}
