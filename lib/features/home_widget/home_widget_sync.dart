import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:home_widget/home_widget.dart';
import 'package:lumina/core/enums/app_currency.dart';
import 'package:lumina/features/settings/presentation/cubits/currency_cubit.dart';
import 'package:lumina/features/transactions/domain/entities/history_expense.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_state.dart';

/// What the home-screen widget needs. Raw month figures, not the final
/// "safe today": the widget recomputes that itself after midnight, so it
/// never shows yesterday's number in the morning.
@immutable
class HomeWidgetPayload {
  const HomeWidgetPayload({
    required this.date,
    required this.limit,
    required this.spentBeforeToday,
    required this.spentToday,
  });

  final DateTime date;
  final double limit;
  final double spentBeforeToday;
  final double spentToday;

  static HomeWidgetPayload from({
    required List<HistoryExpense> records,
    required double limit,
    required DateTime now,
  }) {
    var before = 0.0;
    var today = 0.0;
    for (final r in records) {
      if (!r.isExpense) continue;
      final d = r.date;
      if (d.year != now.year || d.month != now.month) continue;
      if (d.day == now.day) {
        today += r.price;
      } else if (d.day < now.day) {
        before += r.price;
      }
    }
    return HomeWidgetPayload(
      date: DateTime(now.year, now.month, now.day),
      limit: limit,
      spentBeforeToday: before,
      spentToday: today,
    );
  }

  /// Strings only: read the same way on every Android version.
  Map<String, String> toStorage() {
    String two(int v) => v.toString().padLeft(2, '0');
    return {
      'lw_date': '${date.year}-${two(date.month)}-${two(date.day)}',
      'lw_limit': limit.toStringAsFixed(2),
      'lw_spent_before': spentBeforeToday.toStringAsFixed(2),
      'lw_spent_today': spentToday.toStringAsFixed(2),
    };
  }
}

/// Keeps the Android home-screen widget up to date and handles its taps:
/// the "+" opens the "add expense" screen.
class HomeWidgetSync extends StatefulWidget {
  const HomeWidgetSync({super.key, required this.child});

  final Widget child;

  static const _providers = [
    'ua.mironyuk.lumina.LuminaWidgetSmall',
    'ua.mironyuk.lumina.LuminaWidgetWide',
  ];

  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  State<HomeWidgetSync> createState() => _HomeWidgetSyncState();
}

class _HomeWidgetSyncState extends State<HomeWidgetSync>
    with WidgetsBindingObserver {
  StreamSubscription<Uri?>? _clicks;
  String? _lastSaved;

  @override
  void initState() {
    super.initState();
    if (!HomeWidgetSync.supported) return;
    WidgetsBinding.instance.addObserver(this);
    _clicks = HomeWidget.widgetClicked.listen(_handle);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      unawaited(_push());
      try {
        _handle(await HomeWidget.initiallyLaunchedFromHomeWidget());
      } catch (_) {}
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Language changed: the widget's labels follow the app's language.
    if (HomeWidgetSync.supported) unawaited(_push());
  }

  @override
  void dispose() {
    _clicks?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) unawaited(_push());
  }

  void _handle(Uri? uri) {
    if (uri == null || !mounted) return;
    if (uri.host == 'add') context.pushNamed('add-transaction');
  }

  Future<void> _push() async {
    if (!mounted) return;
    final history = context.read<HistoryCubit>().state;
    final AppCurrency currency = context.read<CurrencyCubit>().state;
    final lang = Localizations.maybeLocaleOf(context)?.languageCode ?? 'uk';
    final data = {
      ...HomeWidgetPayload.from(
        records: history.allRecords,
        limit: history.budgetLimit,
        now: DateTime.now(),
      ).toStorage(),
      'lw_currency': currency.symbol,
      'lw_lang': lang,
    };
    final key = data.toString();
    if (key == _lastSaved) return;
    _lastSaved = key;
    try {
      for (final e in data.entries) {
        await HomeWidget.saveWidgetData<String>(e.key, e.value);
      }
      for (final name in HomeWidgetSync._providers) {
        await HomeWidget.updateWidget(qualifiedAndroidName: name);
      }
    } catch (e, st) {
      debugPrint('Home widget update failed: $e\n$st');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!HomeWidgetSync.supported) return widget.child;
    return MultiBlocListener(
      listeners: [
        BlocListener<HistoryCubit, HistoryState>(
          listenWhen: (a, b) =>
              !identical(a.allRecords, b.allRecords) ||
              a.budgetLimit != b.budgetLimit,
          listener: (_, __) => _push(),
        ),
        BlocListener<CurrencyCubit, AppCurrency>(
          listener: (_, __) => _push(),
        ),
      ],
      child: widget.child,
    );
  }
}
