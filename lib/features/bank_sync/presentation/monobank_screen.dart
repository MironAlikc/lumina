import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lumina/core/di/injection_container.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_palette.dart';
import 'package:lumina/core/utils/money.dart';
import 'package:lumina/features/accounts/presentation/cubits/account_cubit.dart';
import 'package:lumina/features/bank_sync/data/monobank_api.dart';
import 'package:lumina/features/bank_sync/data/monobank_sync_service.dart';
import 'package:lumina/features/bank_sync/domain/mono_models.dart';
import 'package:lumina/features/pro/presentation/pro_gate.dart';
import 'package:lumina/features/settings/presentation/cubits/currency_cubit.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';
import 'package:lumina/l10n/app_localizations.dart';

class MonobankScreen extends StatefulWidget {
  const MonobankScreen({super.key});

  @override
  State<MonobankScreen> createState() => _MonobankScreenState();
}

class _MonobankScreenState extends State<MonobankScreen> {
  final MonobankSyncService _service = sl<MonobankSyncService>();
  final _token = TextEditingController();

  bool? _connected;
  bool _busy = false;
  String? _error;
  List<MonoAccount>? _cards;
  Duration _cooldown = Duration.zero;
  Timer? _ticker;

  /// After linking, the first import waits for the 60 s API limit and then
  /// starts by itself.
  bool _autoSyncPending = false;

  @override
  void initState() {
    super.initState();
    _refreshState();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _token.dispose();
    super.dispose();
  }

  Future<void> _refreshState() async {
    final connected = await _service.isConnected();
    if (!mounted) return;
    setState(() => _connected = connected);
    _startTicker();
  }

  void _startTicker() {
    _ticker?.cancel();
    if (!mounted) return;
    setState(() => _cooldown = _service.cooldownLeft());
    if (_cooldown == Duration.zero) {
      // Linked right at the end of a cooldown: start the first import now.
      if (_autoSyncPending && _connected == true) {
        _autoSyncPending = false;
        _sync();
      }
      return;
    }
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      final left = _service.cooldownLeft();
      setState(() => _cooldown = left);
      if (left == Duration.zero) {
        t.cancel();
        if (_autoSyncPending) {
          _autoSyncPending = false;
          _sync();
        }
      }
    });
  }

  String _errorText(Object e, AppLocalizations loc) => switch (e) {
        MonobankAuthException() => loc.monoInvalidToken,
        MonobankRateLimitException() ||
        MonobankCooldownException() =>
          loc.monoRateLimited,
        _ => loc.monoNetworkError,
      };

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text != null && text.isNotEmpty) {
      _token.text = text;
      setState(() => _error = null);
    }
  }

  Future<void> _connect() async {
    final token = _token.text.trim();
    if (token.isEmpty || _busy) return;
    if (!await requirePro(context, ProFeature.monobank)) return;
    if (!mounted) return;
    final loc = AppLocalizations.of(context)!;
    FocusScope.of(context).unfocus();
    final currency = context.read<CurrencyCubit>().state;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final cards = await _service.fetchAccounts(token, currency);
      if (!mounted) return;
      if (cards.isEmpty) {
        setState(() => _error = loc.monoNoCards);
      } else if (cards.length == 1) {
        await _link(cards.single);
      } else {
        setState(() => _cards = cards);
      }
    } on MonobankException catch (e) {
      if (mounted) setState(() => _error = _errorText(e, loc));
    } finally {
      if (mounted) setState(() => _busy = false);
      _startTicker();
    }
  }

  Future<void> _link(MonoAccount card) async {
    setState(() => _busy = true);
    try {
      await _service.link(
        token: _token.text.trim(),
        card: card,
        accounts: context.read<AccountCubit>(),
      );
      HapticFeedback.mediumImpact();
      _token.clear();
      _cards = null;
      _autoSyncPending = true;
      await _refreshState();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sync() async {
    if (_busy) return;
    if (!await requirePro(context, ProFeature.monobank)) return;
    if (!mounted) return;
    final loc = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final added = await _service.sync(
        accounts: context.read<AccountCubit>(),
        history: context.read<HistoryCubit>(),
      );
      HapticFeedback.lightImpact();
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              added == 0 ? loc.monoNothingNew : loc.monoImported(added),
            ),
          ),
        );
    } on MonobankException catch (e) {
      if (mounted) setState(() => _error = _errorText(e, loc));
    } finally {
      if (mounted) setState(() => _busy = false);
      _startTicker();
    }
  }

  Future<void> _disconnect() async {
    final loc = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(loc.monoDisconnectConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(loc.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: LuminaColors.error),
            child: Text(loc.monoDisconnect),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _service.disconnect();
    _autoSyncPending = false;
    await _refreshState();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        scrolledUnderElevation: 0,
        title: Text(loc.monoTitle),
      ),
      body: SafeArea(
        child: switch (_connected) {
          null => const Center(child: CircularProgressIndicator()),
          true => _connectedView(loc, palette),
          false => _cards != null
              ? _cardPicker(loc, palette)
              : _connectView(loc, palette),
        },
      ),
    );
  }

  Widget _errorBanner() {
    final error = _error;
    if (error == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: LuminaColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: LuminaColors.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              error,
              style: const TextStyle(
                color: LuminaColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _connectView(AppLocalizations loc, LuminaPalette palette) {
    Widget step(int n, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: LuminaColors.accent.withValues(alpha: 0.15),
                child: Text(
                  '$n',
                  style: const TextStyle(
                    color: LuminaColors.accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(color: palette.textMain, fontSize: 14.5),
                ),
              ),
            ],
          ),
        );

    final waiting = _cooldown > Duration.zero;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          loc.monoIntro,
          style: TextStyle(
            fontSize: 16,
            height: 1.4,
            fontWeight: FontWeight.w600,
            color: palette.textMain,
          ),
        ),
        const SizedBox(height: 16),
        step(1, loc.monoStep1),
        step(2, loc.monoStep2),
        step(3, loc.monoStep3),
        const SizedBox(height: 16),
        TextField(
          controller: _token,
          autocorrect: false,
          enableSuggestions: false,
          obscureText: true,
          onChanged: (_) => setState(() => _error = null),
          decoration: InputDecoration(
            labelText: loc.monoTokenHint,
            filled: true,
            fillColor: palette.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            suffixIcon: TextButton(
              onPressed: _paste,
              child: Text(loc.monoPaste),
            ),
          ),
        ),
        _errorBanner(),
        const SizedBox(height: 16),
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: _busy || waiting || _token.text.trim().isEmpty
                ? null
                : _connect,
            style: FilledButton.styleFrom(
              backgroundColor: LuminaColors.accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    waiting
                        ? loc.monoWait('${_cooldown.inSeconds}')
                        : loc.monoConnect,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lock_outline_rounded,
                size: 16, color: palette.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                loc.monoSecurityNote,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  color: palette.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _cardPicker(AppLocalizations loc, LuminaPalette palette) {
    final locale = Localizations.localeOf(context).toString();
    final symbol = context.read<CurrencyCubit>().state.symbol;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          loc.monoChooseCard,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: palette.textMain,
          ),
        ),
        const SizedBox(height: 12),
        for (final card in _cards!)
          Card(
            color: palette.surface,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListTile(
              enabled: !_busy,
              leading: const Icon(
                Icons.credit_card_rounded,
                color: LuminaColors.accent,
              ),
              title: Text(
                'Monobank ${card.shortPan}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: palette.textMain,
                ),
              ),
              subtitle: Text(
                Money.format(card.balance / 100, locale, symbol: symbol),
                style: TextStyle(color: palette.textSecondary),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _link(card),
            ),
          ),
      ],
    );
  }

  Widget _connectedView(AppLocalizations loc, LuminaPalette palette) {
    final locale = Localizations.localeOf(context).toString();
    final last = _service.store.lastSync;
    final waiting = _cooldown > Duration.zero;
    final lastText = last == null
        ? (_autoSyncPending ? loc.monoFirstSyncSoon : loc.monoNeverSynced)
        : loc.monoLastSync(DateFormat.MMMd(locale).add_Hm().format(last));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF1C1C1E),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.credit_card_rounded, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monobank ${_service.store.pan ?? ''}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lastText,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.check_circle_rounded,
                color: LuminaColors.success,
              ),
            ],
          ),
        ),
        _errorBanner(),
        const SizedBox(height: 16),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: _busy || waiting ? null : _sync,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.sync_rounded),
            label: Text(
              waiting
                  ? loc.monoWait('${_cooldown.inSeconds}')
                  : loc.monoSyncNow,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: LuminaColors.accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          loc.monoAutoNote,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5, color: palette.textSecondary),
        ),
        const SizedBox(height: 24),
        TextButton(
          onPressed: _busy ? null : _disconnect,
          style: TextButton.styleFrom(foregroundColor: LuminaColors.error),
          child: Text(loc.monoDisconnect),
        ),
      ],
    );
  }
}
