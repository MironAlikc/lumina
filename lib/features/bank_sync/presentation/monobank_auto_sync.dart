import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumina/core/di/injection_container.dart';
import 'package:lumina/features/accounts/presentation/cubits/account_cubit.dart';
import 'package:lumina/features/bank_sync/data/monobank_sync_service.dart';
import 'package:lumina/features/pro/presentation/pro_cubit.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';
import 'package:lumina/l10n/app_localizations.dart';

/// Pulls new Monobank operations on its own: when the app opens and each
/// time it comes back to the foreground, so card payments just appear.
///
/// Quiet by design: never blocks the UI, never shows errors (the Monobank
/// screen does that), and respects the bank's one-request-per-minute limit.
class MonobankAutoSync extends StatefulWidget {
  const MonobankAutoSync({super.key, required this.child});

  final Widget child;

  /// Not more often than this, even if the app is switched to and fro.
  static const minGap = Duration(minutes: 2);

  @override
  State<MonobankAutoSync> createState() => _MonobankAutoSyncState();
}

class _MonobankAutoSyncState extends State<MonobankAutoSync>
    with WidgetsBindingObserver {
  final _service = sl<MonobankSyncService>();
  Timer? _nextCard;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _service.addListener(_scheduleNext);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    _nextCard?.cancel();
    _service.removeListener(_scheduleNext);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  /// Starts a round over all cards unless they are fresh already.
  void _refresh() {
    final threshold = DateTime.now().subtract(MonobankAutoSync.minGap);
    final stale = _service.store.cards
        .any((c) => c.lastSync == null || c.lastSync!.isBefore(threshold));
    if (stale) _service.markAllDue();
    _syncNext();
  }

  /// One card per request, one request per minute: the rest wait here.
  void _scheduleNext() {
    _nextCard?.cancel();
    if (!_service.hasPending) return;
    _nextCard = Timer(
      _service.cooldownLeft() + const Duration(seconds: 1),
      _syncNext,
    );
  }

  Future<void> _syncNext() async {
    if (!mounted || !context.read<ProCubit>().state) return;
    if (!_service.hasPending) return;
    if (_service.cooldownLeft() > Duration.zero) return _scheduleNext();
    if (!await _service.isConnected() || !mounted) return;

    final loc = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final added = await _service.sync(
        accounts: context.read<AccountCubit>(),
        history: context.read<HistoryCubit>(),
      );
      if (added > 0 && mounted) {
        messenger?.showSnackBar(
          SnackBar(content: Text(loc.monoAutoAdded(added))),
        );
      }
    } catch (e) {
      debugPrint('Monobank auto-sync skipped: $e');
    }
  }

  // Pro status is confirmed by the store a moment after launch; sync as
  // soon as it turns on instead of waiting for the next resume.
  @override
  Widget build(BuildContext context) => BlocListener<ProCubit, bool>(
        listenWhen: (was, isPro) => !was && isPro,
        listener: (_, __) => _refresh(),
        child: widget.child,
      );
}
