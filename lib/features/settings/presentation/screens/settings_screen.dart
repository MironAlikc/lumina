import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lumina/features/reminder/presentation/reminder_settings_tile.dart';
import 'package:lumina/core/di/injection_container.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/features/bank_sync/data/monobank_sync_service.dart';
import 'package:lumina/features/budgets/presentation/widgets/budget_limit_tile.dart';
import 'package:lumina/features/pro/data/pro_service.dart';
import 'package:lumina/features/pro/presentation/pro_cubit.dart';
import 'package:lumina/features/pro/presentation/pro_gate.dart';
import 'package:lumina/features/settings/presentation/widgets/backup_settings_tile.dart';
import 'package:lumina/features/settings/presentation/widgets/currency_settings_tile.dart';
import 'package:lumina/features/settings/presentation/widgets/export_settings_tile.dart';
import 'package:lumina/features/settings/presentation/widgets/language_settings_tile.dart';
import 'package:lumina/features/settings/presentation/widgets/profile_card.dart';
import 'package:lumina/features/settings/presentation/widgets/settings_section_title.dart';
import 'package:lumina/features/settings/presentation/widgets/settings_tile.dart';
import 'package:lumina/features/settings/presentation/widgets/theme_settings_tile.dart';
import 'package:lumina/features/settings/presentation/widgets/app_lock_tile.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_state.dart';
import 'package:lumina/core/constants/legal_links.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:lumina/l10n/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static double _spentThisMonth(HistoryState state) {
    final now = DateTime.now();
    var sum = 0.0;
    for (final r in state.allRecords) {
      if (r.isExpense && r.date.year == now.year && r.date.month == now.month) {
        sum += r.price;
      }
    }
    return (sum * 100).round() / 100;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isTablet = MediaQuery.sizeOf(context).width > 600;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? LuminaColors.darkBackground : LuminaColors.background;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isTablet ? 700 : double.infinity,
            ),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                MediaQuery.paddingOf(context).bottom + 120,
              ),
              children: [
                const ProfileCard(),
                const SizedBox(height: 16),
                const _ProBanner(),
                const SizedBox(height: 16),
                SettingsSectionTitle(loc.budgetManagement),
                SettingsTile(
                  icon: Icons.account_balance_wallet_rounded,
                  iconColor: LuminaColors.success,
                  title: loc.myAccounts,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    context.pushNamed('accounts');
                  },
                ),
                const _MonobankTile(),
                BlocBuilder<HistoryCubit, HistoryState>(
                  buildWhen: (p, n) =>
                      p.budgetLimit != n.budgetLimit ||
                      !listEquals(p.allRecords, n.allRecords),
                  builder: (context, state) => BudgetLimitTile(
                    limit: state.budgetLimit,
                    spentThisMonth: _spentThisMonth(state),
                  ),
                ),
                SettingsTile(
                  icon: Icons.pie_chart_outline_rounded,
                  iconColor: LuminaColors.primary,
                  title: loc.categoryBudgets,
                  onTap: () async {
                    HapticFeedback.lightImpact();
                    if (!await requirePro(context, ProFeature.budgets)) return;
                    if (context.mounted) context.pushNamed('budgets');
                  },
                ),
                SettingsTile(
                  icon: Icons.savings_rounded,
                  iconColor: LuminaColors.success,
                  title: loc.goalsAndSavings,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    context.pushNamed('goals');
                  },
                ),
                const SizedBox(height: 16),
                SettingsSectionTitle(loc.appSection),
                SettingsTile(
                  icon: Icons.repeat_rounded,
                  iconColor: LuminaColors.primary,
                  title: loc.recurringPayments,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    context.pushNamed('recurring');
                  },
                ),
                const ReminderSettingsTiles(),
                const ExportSettingsTile(),
                const BackupSettingsTile(),
                const CurrencySettingsTile(),
                const LanguageSettingsTile(),
                const ThemeSettingsTile(),
                const AppLockTile(),
                SettingsTile(
                  icon: Icons.privacy_tip_outlined,
                  iconColor: LuminaColors.textSecondary,
                  title: loc.legalPrivacyShort,
                  onTap: () => LegalLinks.open(LegalLinks.privacy),
                ),
                const _ReportProblemTile(),
                const SizedBox(height: 24),
                const _VersionFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MonobankTile extends StatefulWidget {
  const _MonobankTile();

  @override
  State<_MonobankTile> createState() => _MonobankTileState();
}

class _MonobankTileState extends State<_MonobankTile> {
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final pan = sl<MonobankSyncService>().store.pan;
    // Near-black brand colour vanishes on the dark theme.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SettingsTile(
      icon: Icons.sync_alt_rounded,
      iconColor: isDark ? LuminaColors.darkTextMain : const Color(0xFF1C1C1E),
      title: loc.monoTitle,
      subtitle: pan == null ? loc.monoNotConnected : loc.monoConnectedAs(pan),
      onTap: () async {
        HapticFeedback.lightImpact();
        // Connecting needs Pro; an existing link can always be opened
        // (e.g. to disconnect after the subscription ended).
        if (pan == null && !await requirePro(context, ProFeature.monobank)) {
          return;
        }
        if (!context.mounted) return;
        await context.pushNamed('monobank');
        // Connect / disconnect changes the subtitle.
        if (mounted) setState(() {});
      },
    );
  }
}

/// Top of Settings: an invitation to Pro, or a quiet "Pro is active".
class _ProBanner extends StatelessWidget {
  const _ProBanner();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isPro = context.watch<ProCubit>().state;

    return Material(
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [LuminaColors.accent, LuminaColors.accentDeep],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            context.pushNamed('pro');
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(
                  Icons.workspace_premium_rounded,
                  color: Colors.white,
                  size: 30,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isPro ? loc.proActive : loc.proSettingsTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isPro ? loc.proActiveHint : loc.proSettingsHint,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// App version at the bottom of Settings. Five taps open the reviewer
/// access-code field (see "App access" in Play Console / App Review notes).
class _VersionFooter extends StatefulWidget {
  const _VersionFooter();

  @override
  State<_VersionFooter> createState() => _VersionFooterState();
}

class _VersionFooterState extends State<_VersionFooter> {
  // Read from the build (pubspec.yaml `version:`), never hard-coded.
  final Future<PackageInfo> _info = PackageInfo.fromPlatform();
  int _taps = 0;
  DateTime _lastTap = DateTime(0);

  void _onTap() {
    final now = DateTime.now();
    // Taps must be quick, so the field does not open by accident.
    _taps =
        now.difference(_lastTap) < const Duration(seconds: 2) ? _taps + 1 : 1;
    _lastTap = now;
    if (_taps >= 5) {
      _taps = 0;
      _openCodeDialog();
    }
  }

  Future<void> _openCodeDialog() async {
    final loc = AppLocalizations.of(context)!;
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _ReviewCodeDialog(),
    );
    if (code == null || !mounted) return;

    final ok = await sl<ProService>().redeemReviewCode(code);
    if (!mounted) return;
    if (ok) {
      context.read<ProCubit>().markPro();
      HapticFeedback.mediumImpact();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? loc.reviewAccessDone : loc.reviewAccessWrong),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Center(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: FutureBuilder<PackageInfo>(
            future: _info,
            builder: (context, snap) => Text(
              loc.appVersionLabel(snap.data?.version ?? '…'),
              style: const TextStyle(
                color: LuminaColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Owns its text controller, so it is disposed only after the dialog's
/// closing animation has finished (disposing it right after `pop` crashes).
class _ReviewCodeDialog extends StatefulWidget {
  const _ReviewCodeDialog();

  @override
  State<_ReviewCodeDialog> createState() => _ReviewCodeDialogState();
}

class _ReviewCodeDialogState extends State<_ReviewCodeDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(loc.reviewAccessTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(hintText: loc.reviewAccessHint),
        onSubmitted: (v) => Navigator.of(context).pop(v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(loc.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(loc.reviewAccessApply),
        ),
      ],
    );
  }
}

/// Opens an email to support with the app version and system filled in,
/// so a tester can report a problem without hunting for an address.
class _ReportProblemTile extends StatelessWidget {
  const _ReportProblemTile();

  Future<void> _report(BuildContext context) async {
    HapticFeedback.lightImpact();
    final loc = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final locale = Localizations.localeOf(context).toString();

    var version = '?';
    try {
      final info = await PackageInfo.fromPlatform();
      version = '${info.version} (${info.buildNumber})';
    } catch (_) {}

    final system = kIsWeb
        ? 'web'
        : '${Platform.operatingSystem} ${Platform.operatingSystemVersion}';
    final body = '${loc.reportProblemBody}\n\n\n'
        '— — —\n'
        'Lumina $version\n'
        '$system\n'
        'Locale: $locale';

    final opened = await LegalLinks.email(
      subject: loc.reportProblemSubject,
      body: body,
    );
    if (!opened) {
      messenger.showSnackBar(
        SnackBar(
            content: Text(loc.reportProblemNoMail(LegalLinks.supportEmail))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return SettingsTile(
      icon: Icons.bug_report_outlined,
      iconColor: LuminaColors.textSecondary,
      title: loc.reportProblem,
      subtitle: loc.reportProblemHint,
      onTap: () => _report(context),
    );
  }
}
