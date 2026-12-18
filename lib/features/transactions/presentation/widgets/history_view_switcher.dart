import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lumina/core/theme/lumina_palette.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_state.dart';
import 'package:lumina/l10n/app_localizations.dart';

/// "List · Calendar · Table": every view is named, nothing hidden
/// behind a cycling icon.
class HistoryViewSwitcher extends StatelessWidget {
  const HistoryViewSwitcher({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final HistoryViewMode mode;
  final ValueChanged<HistoryViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: palette.cardMintBorder.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          for (final (m, icon, label) in [
            (
              HistoryViewMode.list,
              Icons.format_list_bulleted_rounded,
              loc.historyViewList,
            ),
            (
              HistoryViewMode.calendar,
              Icons.calendar_month_rounded,
              loc.historyViewCalendar,
            ),
            (
              HistoryViewMode.table,
              Icons.table_chart_rounded,
              loc.historyViewTable,
            ),
          ])
            Expanded(
              child: _Tab(
                icon: icon,
                label: label,
                selected: mode == m,
                onTap: () {
                  if (mode == m) return;
                  HapticFeedback.selectionClick();
                  onChanged(m);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = selected ? palette.textMain : palette.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? palette.cardMint : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 15, color: color),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
