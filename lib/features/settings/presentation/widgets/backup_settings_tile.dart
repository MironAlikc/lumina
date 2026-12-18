import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lumina/core/services/backup_service.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_dimensions.dart';
import 'package:lumina/core/widgets/lumina_snack_bar.dart';
import 'package:lumina/features/accounts/presentation/cubits/account_cubit.dart';
import 'package:lumina/features/categories/presentation/cubits/categories_cubit.dart';
import 'package:lumina/features/pro/presentation/pro_gate.dart';
import 'package:lumina/features/settings/presentation/cubits/currency_cubit.dart';
import 'package:lumina/features/settings/presentation/cubits/language_cubit.dart';
import 'package:lumina/features/settings/presentation/widgets/settings_tile.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';
import 'package:lumina/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

enum _BackupAction { create, restore, undo }

class BackupSettingsTile extends StatefulWidget {
  const BackupSettingsTile({super.key});

  @override
  State<BackupSettingsTile> createState() => _BackupSettingsTileState();
}

class _BackupSettingsTileState extends State<BackupSettingsTile> {
  static const _service = BackupService();
  bool _busy = false;

  Future<void> _openSheet() async {
    if (_busy) return;
    HapticFeedback.lightImpact();
    final hasUndo = await _service.hasUndo();
    if (!mounted) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final action = await showModalBottomSheet<_BackupAction>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      backgroundColor: isDark ? LuminaColors.darkSurface : LuminaColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(LuminaDimensions.radiusLarge),
        ),
      ),
      builder: (_) => _BackupSheet(hasUndo: hasUndo),
    );
    if (action == null || !mounted) return;

    switch (action) {
      case _BackupAction.create:
        // Creating a backup is Pro; restoring is always free — people must
        // never lose access to their own data when a subscription ends.
        if (!await requirePro(context, ProFeature.backup)) return;
        if (!mounted) return;
        await _run(_create);
      case _BackupAction.restore:
        await _run(_restore);
      case _BackupAction.undo:
        await _run(_undo);
    }
  }

  Future<void> _run(Future<void> Function() task) async {
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      await task();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create() async {
    final loc = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final box = context.findRenderObject() as RenderBox?;
    final origin =
        box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    try {
      final file = await _service.writeBackupFile();
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/json')],
        sharePositionOrigin: origin,
      );
    } catch (e) {
      debugPrint('Backup create failed: $e');
      LuminaSnackBar.show(messenger, message: loc.backupFailed);
    }
  }

  Future<void> _restore() async {
    final loc = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final messenger = ScaffoldMessenger.of(context);

    final BackupSnapshot snapshot;
    try {
      // FileType.any: some Android pickers hide .json under custom filters.
      // The content is validated anyway.
      final picked = await FilePicker.platform.pickFiles(withData: true);
      final file = picked?.files.singleOrNull;
      if (file == null) return;
      final bytes = file.bytes ??
          (file.path != null ? await File(file.path!).readAsBytes() : null);
      if (bytes == null) throw const BackupFormatException('empty');
      snapshot = _service.parse(utf8.decode(bytes));
    } on BackupFormatException catch (e) {
      LuminaSnackBar.show(
        messenger,
        icon: Icons.error_outline_rounded,
        message: e.reason == 'newer app version'
            ? loc.backupNewerVersion
            : loc.backupInvalidFile,
      );
      return;
    } on FormatException {
      // Not UTF-8 text.
      LuminaSnackBar.show(
        messenger,
        icon: Icons.error_outline_rounded,
        message: loc.backupInvalidFile,
      );
      return;
    } catch (e) {
      debugPrint('Backup pick failed: $e');
      LuminaSnackBar.show(messenger, message: loc.backupFailed);
      return;
    }

    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (ctx) => AlertDialog(
        title: Text(loc.backupRestoreConfirmTitle),
        content: Text(
          loc.backupRestoreConfirmBody(
            DateFormat.yMMMMd(locale).add_Hm().format(snapshot.createdAt),
            '${snapshot.transactions.length}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(loc.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(loc.backupRestoreConfirmAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await _service.restore(snapshot);
      await _reloadApp();
      HapticFeedback.mediumImpact();
      LuminaSnackBar.show(
        messenger,
        icon: Icons.check_circle_rounded,
        message: loc.backupRestored,
        actionLabel: loc.undo,
        onAction: () => _run(_undo),
      );
    } catch (e) {
      debugPrint('Backup restore failed: $e');
      LuminaSnackBar.show(messenger, message: loc.backupFailed);
    }
  }

  Future<void> _undo() async {
    // Can be triggered from a snack bar after this tile was disposed.
    if (!mounted) return;
    final loc = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _service.undoLastRestore();
      await _reloadApp();
      LuminaSnackBar.show(
        messenger,
        icon: Icons.restore_rounded,
        message: loc.backupUndone,
      );
    } catch (e) {
      debugPrint('Backup undo failed: $e');
      LuminaSnackBar.show(messenger, message: loc.backupFailed);
    }
  }

  /// Cubits that cache box contents re-read them; goals, budgets and
  /// recurring payments watch their boxes and update by themselves.
  Future<void> _reloadApp() async {
    if (!mounted) return;
    final history = context.read<HistoryCubit>();
    final accounts = context.read<AccountCubit>();
    final categories = context.read<CategoriesCubit>();
    final currency = context.read<CurrencyCubit>();
    final language = context.read<LanguageCubit>();
    await Future.wait([
      accounts.loadAccounts(),
      categories.loadCategories(),
      currency.hydrate(),
      language.hydrate(),
    ]);
    await history.loadRecords();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return SettingsTile(
      icon: Icons.cloud_sync_rounded,
      iconColor: LuminaColors.primary,
      title: loc.backupTitle,
      subtitle: loc.backupSubtitle,
      trailing: _busy
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : null,
      onTap: _openSheet,
    );
  }
}

class _BackupSheet extends StatelessWidget {
  const _BackupSheet({required this.hasUndo});

  final bool hasUndo;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;

    Widget item(
      IconData icon,
      Color color,
      String title,
      String? subtitle,
      _BackupAction action,
    ) {
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: mainText,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle,
                style: TextStyle(color: secondaryText, fontSize: 12.5),
              ),
        onTap: () => Navigator.of(context).pop(action),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: secondaryText.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              loc.backupTitle,
              style: TextStyle(
                color: mainText,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          item(
            Icons.ios_share_rounded,
            LuminaColors.primary,
            loc.backupCreate,
            loc.backupCreateHint,
            _BackupAction.create,
          ),
          item(
            Icons.settings_backup_restore_rounded,
            LuminaColors.warning,
            loc.backupRestore,
            loc.backupRestoreHint,
            _BackupAction.restore,
          ),
          if (hasUndo)
            item(
              Icons.undo_rounded,
              LuminaColors.error,
              loc.backupUndo,
              null,
              _BackupAction.undo,
            ),
        ],
      ),
    );
  }
}
