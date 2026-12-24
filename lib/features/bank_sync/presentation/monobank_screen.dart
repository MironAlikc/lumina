import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lumina/core/di/injection_container.dart';
import 'package:lumina/core/theme/lumina_input_border.dart';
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

  /// Cards to choose from, with the token they were loaded with.
  List<MonoAccount>? _cards;
  String _cardsToken = '';
  Set<String> _selected = {};
  Duration _cooldown = Duration.zero;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _service.addListener(_startTicker);
    _refreshState();
  }

  @override
  void dispose() {
    _service.removeListener(_startTicker);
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
    if (_cooldown == Duration.zero) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _cooldown = _service.cooldownLeft());
      if (_cooldown == Duration.zero) t.cancel();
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

  Future<void> _connect() => _loadCards(_token.text.trim());

  Future<void> _changeCards() async {
    final token = await _service.store.readToken();
    if (token != null) await _loadCards(token);
  }

  Future<void> _loadCards(String token) async {
    if (token.isEmpty || _busy || !mounted) return;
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
      final linked = {for (final c in _service.store.cards) c.cardId};
      setState(() {
        if (cards.isEmpty) {
          _error = loc.monoNoCards;
          return;
        }
        _cards = cards;
        _cardsToken = token;
        // First time: everything on, nothing gets forgotten.
        _selected = {
          for (final c in cards)
            if (linked.isEmpty || linked.contains(c.id)) c.id,
        };
      });
      if (linked.isEmpty && cards.length == 1) await _saveCards();
    } on MonobankException catch (e) {
      if (mounted) setState(() => _error = _errorText(e, loc));
    } finally {
      if (mounted) setState(() => _busy = false);
      _startTicker();
    }
  }

  Future<void> _saveCards() async {
    final cards = _cards;
    if (cards == null || _selected.isEmpty) return;
    setState(() => _busy = true);
    try {
      await _service.setCards(
        token: _cardsToken,
        offered: cards,
        selected: _selected,
        accounts: context.read<AccountCubit>(),
      );
      HapticFeedback.mediumImpact();
      _token.clear();
      _cards = null;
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
    _service.markAllDue();
    try {
      final added = await _service.sync(
        accounts: context.read<AccountCubit>(),
        history: context.read<HistoryCubit>(),
      );
      HapticFeedback.lightImpact();
      // The other cards follow by themselves; it is too early for "nothing".
      if (added == 0 && _service.hasPending) return;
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
          _ when _cards != null => _cardPicker(loc, palette),
          true => _connectedView(loc, palette),
          false => _connectView(loc, palette),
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
            border: LuminaInputBorder(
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
            child: CheckboxListTile(
              enabled: !_busy,
              value: _selected.contains(card.id),
              activeColor: LuminaColors.accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              secondary: const Icon(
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
              onChanged: (on) => setState(
                () => on == true
                    ? _selected.add(card.id)
                    : _selected.remove(card.id),
              ),
            ),
          ),
        const SizedBox(height: 8),
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: _busy || _selected.isEmpty ? null : _saveCards,
            style: FilledButton.styleFrom(
              backgroundColor: LuminaColors.accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              loc.save,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _connectedView(AppLocalizations loc, LuminaPalette palette) {
    final locale = Localizations.localeOf(context).toString();
    final time = DateFormat.MMMd(locale).add_Hm();
    final waiting = _cooldown > Duration.zero;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        for (final card in _service.store.cards)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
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
                        'Monobank ${card.pan}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        switch (card.lastSync) {
                          null => loc.monoFirstSyncSoon,
                          final last => loc.monoLastSync(time.format(last)),
                        },
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  card.lastSync == null
                      ? Icons.schedule_rounded
                      : Icons.check_circle_rounded,
                  color: card.lastSync == null
                      ? Colors.white70
                      : LuminaColors.success,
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
          onPressed: _busy || waiting ? null : _changeCards,
          child: Text(loc.monoChooseCard),
        ),
        TextButton(
          onPressed: _busy ? null : _disconnect,
          style: TextButton.styleFrom(foregroundColor: LuminaColors.error),
          child: Text(loc.monoDisconnect),
        ),
      ],
    );
  }
}
