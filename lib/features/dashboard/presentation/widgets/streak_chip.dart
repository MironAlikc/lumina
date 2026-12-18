import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lumina/core/database/hive_client.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/features/dashboard/domain/usecases/calculate_streak_usecase.dart';
import 'package:lumina/features/transactions/domain/entities/history_expense.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';
import 'package:lumina/l10n/app_localizations.dart';

/// "🔥 5 days within limit" under the limit panel. Quiet when there is no
/// streak: no reproach, just nothing. Celebrates 3 / 7 / 14 / 30 days once
/// per streak.
class StreakChip extends StatefulWidget {
  const StreakChip({super.key, required this.limit});

  final double limit;

  static const milestones = [3, 7, 14, 30];
  static const _celebratedKey = 'streak_celebrated';

  @override
  State<StreakChip> createState() => _StreakChipState();
}

class _StreakChipState extends State<StreakChip> {
  static const _calc = CalculateStreakUseCase();
  String? _shownThisSession;

  Box<dynamic>? get _box => Hive.isBoxOpen(HiveClient.settingsBox)
      ? Hive.box<dynamic>(HiveClient.settingsBox)
      : null;

  void _maybeCelebrate(Streak s) {
    final reached = StreakChip.milestones.lastWhere(
      (m) => s.days >= m,
      orElse: () => 0,
    );
    if (reached == 0 || s.start == null) return;
    final id =
        '${s.kind.name}:${s.start!.toIso8601String().substring(0, 10)}:$reached';
    if (_shownThisSession == id || _box?.get(StreakChip._celebratedKey) == id) {
      return;
    }
    _shownThisSession = id;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _box?.put(StreakChip._celebratedKey, id);
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      final loc = AppLocalizations.of(context)!;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Text('🎉', style: TextStyle(fontSize: 40)),
          title: Text(
            s.kind == StreakKind.budget
                ? loc.streakMilestoneBudget(reached)
                : loc.streakMilestoneLogging(reached),
            textAlign: TextAlign.center,
          ),
          content: Text(loc.streakMilestoneBody, textAlign: TextAlign.center),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
            ),
          ],
        ),
      );
    });
  }

  void _explain(StreakKind kind) {
    HapticFeedback.selectionClick();
    final loc = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.streakInfoTitle),
        content: Text(
          kind == StreakKind.budget
              ? loc.streakInfoBudget
              : loc.streakInfoLogging,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final records = context.select<HistoryCubit, List<HistoryExpense>>(
      (c) => c.state.allRecords,
    );
    final streak = _calc(
      records: records,
      limit: widget.limit,
      now: DateTime.now(),
    );
    if (streak.days < 2) return const SizedBox.shrink();
    _maybeCelebrate(streak);

    final budget = streak.kind == StreakKind.budget;
    final bg = budget
        ? LuminaColors.warning.withValues(alpha: 0.14)
        : LuminaColors.primary.withValues(alpha: 0.12);
    final fg = budget ? const Color(0xFF8A4B08) : LuminaColors.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _explain(streak.kind),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Text(
                '${budget ? '🔥' : '✍️'} ${budget ? loc.streakBudget(streak.days) : loc.streakLogging(streak.days)}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: isDark && budget ? LuminaColors.warning : fg,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
