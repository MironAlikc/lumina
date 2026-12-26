import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/utils/money.dart';
import 'package:lumina/features/categories/data/models/custom_category_model.dart';
import 'package:lumina/features/categories/domain/entities/category_entity.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';
import 'package:lumina/l10n/app_localizations.dart';

class _MatrixCol {
  const _MatrixCol({
    required this.id,
    required this.title,
    required this.isIncome,
    this.icon,
    this.color,
  });

  final String id;
  final String title;
  final bool isIncome;
  final IconData? icon;
  final Color? color;
}

class MonthlyMatrixWidget extends StatelessWidget {
  const MonthlyMatrixWidget({
    super.key,
    required this.monthRecords,
    required this.categories,
    required this.month,
    required this.year,
    required this.currencySymbol,
    this.onCategoryHeaderTap,
    this.onDayTap,
    this.onDeleteTransaction,
    this.onEditTransaction,
  });

  final List<HistoryExpenseModel> monthRecords;
  final List<CustomCategory> categories;
  final int month;
  final int year;
  final String currencySymbol;
  final void Function(String? categoryKey)? onCategoryHeaderTap;
  final void Function(int day)? onDayTap;
  final void Function(HistoryExpenseModel transaction)? onDeleteTransaction;
  final void Function(HistoryExpenseModel transaction)? onEditTransaction;

  String _keyOf(HistoryExpenseModel r) {
    if (r.categoryId.isNotEmpty) {
      for (final c in categories) {
        if (c.id == r.categoryId) return c.id;
      }
    }
    final name = r.categoryName?.trim() ?? '';
    if (name.isNotEmpty) {
      for (final c in categories) {
        if (c.id == name || c.name.toLowerCase() == name.toLowerCase()) {
          return c.id;
        }
      }
    }
    if (r.categoryId.isNotEmpty) return r.categoryId;
    if (name.isNotEmpty) return name;
    return 'other';
  }

  double _signed(HistoryExpenseModel r) =>
      r.type == TransactionType.income ? r.price : -r.price;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor =
        isDark ? LuminaColors.darkBackground : LuminaColors.background;
    final surfaceColor =
        isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;

    final filtered = monthRecords
        .where(
          (r) =>
              r.date.month == month &&
              r.date.year == year &&
              r.type != TransactionType.transfer,
        )
        .toList();

    final byDayCat = <int, Map<String, double>>{};
    final catMonth = <String, double>{};
    final dayNet = <int, double>{};

    for (final r in filtered) {
      final day = r.date.day;
      final key = _keyOf(r);
      byDayCat.putIfAbsent(day, () => {});
      byDayCat[day]![key] = (byDayCat[day]![key] ?? 0) + r.price;
      catMonth[key] = (catMonth[key] ?? 0) + r.price;
      dayNet[day] = (dayNet[day] ?? 0) + _signed(r);
    }

    final catById = {for (final c in categories) c.id: c};
    final cols = <_MatrixCol>[];
    final seen = <String>{};

    for (final c in categories) {
      if ((catMonth[c.id] ?? 0) <= 0) continue;
      seen.add(c.id);
      cols.add(
        _MatrixCol(
          id: c.id,
          title: c.localizedName(loc),
          isIncome: c.isIncome,
          icon: c.icon,
          color: c.color,
        ),
      );
    }
    for (final key in catMonth.keys) {
      if (seen.contains(key) || (catMonth[key] ?? 0) <= 0) continue;
      final c = catById[key];
      cols.add(
        _MatrixCol(
          id: key,
          title: c?.localizedName(loc) ??
              (key.startsWith('cat_') ? loc.otherCategory : key),
          isIncome: c?.isIncome ?? false,
          icon: c?.icon,
          color: c?.color,
        ),
      );
    }
    cols.sort((a, b) {
      final t = a.isIncome == b.isIncome ? 0 : (a.isIncome ? 1 : -1);
      return t != 0
          ? t
          : a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });

    final days = dayNet.keys.toList()..sort();
    final grandNet = dayNet.values.fold<double>(0, (s, v) => s + v);

    final headerH = landscape ? 40.0 : 48.0;
    final rowH = landscape ? 36.0 : 44.0;
    final footerH = landscape ? 42.0 : 48.0;

    String money(double v) =>
        Money.format(v.abs(), locale, symbol: currencySymbol);

    if (days.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        child: Text(
          loc.noExpensesForMonth,
          style: TextStyle(color: mainText.withValues(alpha: 0.5)),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenW = MediaQuery.sizeOf(context).width;
        final hPad = landscape ? 8.0 : 20.0;
        final maxW = (constraints.maxWidth.isFinite && constraints.maxWidth > 0
                ? constraints.maxWidth
                : screenW) -
            hPad * 2;

        const minCatW = 108.0;
        const dayW = 60.0;
        var netW = 104.0;
        final catCount = cols.length;
        final leftover = (maxW - dayW - netW).clamp(0.0, maxW).toDouble();
        final catW = catCount == 0
            ? leftover
            : (leftover >= catCount * minCatW
                ? (leftover / catCount).clamp(minCatW, 180.0).toDouble()
                : minCatW);

        if (catCount == 0) {
          netW = (maxW - dayW).clamp(netW, maxW).toDouble();
        }

        Widget cell({
          required double w,
          required double h,
          required Widget child,
          Color? bg,
          Alignment alignment = Alignment.centerLeft,
          EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 8),
        }) {
          return Container(
            width: w,
            height: h,
            alignment: alignment,
            padding: padding,
            color: bg,
            child: child,
          );
        }

        Widget label(String text, {Color? color, double size = 12}) {
          return Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color ?? LuminaColors.primary,
              fontSize: size,
            ),
          );
        }

        Widget dayBadge(int day) {
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              _showDayDetails(
                context,
                day,
                filtered,
                loc,
                locale,
                surfaceColor: surfaceColor,
                mainText: mainText,
              );
              onDayTap?.call(day);
            },
            child: cell(
              w: dayW,
              h: rowH,
              alignment: Alignment.center,
              padding: EdgeInsets.zero,
              child: Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: LuminaColors.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$day',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: LuminaColors.primary,
                    fontSize: 12,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          );
        }

        Widget amountCell(double amount, double w, {required bool income}) {
          return cell(
            w: w,
            h: rowH,
            child: amount > 0
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      money(amount),
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: landscape ? 12 : 13,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: income ? LuminaColors.success : mainText,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          );
        }

        Widget netCell(double net, double h, {Color? bg}) {
          return cell(
            w: netW,
            h: h,
            alignment: Alignment.centerRight,
            bg: bg,
            padding: const EdgeInsets.only(right: 10),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${net >= 0 ? '+' : '−'}${money(net)}',
                maxLines: 1,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: landscape ? 12 : 13,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: net >= 0 ? LuminaColors.success : LuminaColors.error,
                ),
              ),
            ),
          );
        }

        final headerBg = LuminaColors.primary.withValues(alpha: 0.08);
        final footerBg = LuminaColors.primary.withValues(alpha: 0.14);

        final dayHeader = cell(
          w: dayW,
          h: headerH,
          bg: headerBg,
          alignment: Alignment.center,
          child: label(loc.day),
        );
        final dayBody = Column(
          mainAxisSize: MainAxisSize.min,
          children: days.map(dayBadge).toList(),
        );
        final dayFooter = cell(
          w: dayW,
          h: footerH,
          bg: footerBg,
          alignment: Alignment.center,
          child: label(loc.total),
        );

        Widget categoryHeader(_MatrixCol col) {
          return cell(
            w: catW,
            h: headerH,
            bg: headerBg,
            child: InkWell(
              onTap: () => onCategoryHeaderTap?.call(col.id),
              child: Row(
                children: [
                  if (col.icon != null) ...[
                    Icon(
                      col.icon,
                      size: 14,
                      color: col.color ?? LuminaColors.primary,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    // Two lines so "Еда и напитки" fits instead of
                    // being cut to "Еда и н…".
                    child: Text(
                      col.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11.5,
                        height: 1.15,
                        color: mainText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        Widget categoryFooter(_MatrixCol col) {
          return cell(
            w: catW,
            h: footerH,
            bg: footerBg,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                (catMonth[col.id] ?? 0) > 0 ? money(catMonth[col.id]!) : '',
                maxLines: 1,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: col.isIncome ? LuminaColors.success : mainText,
                ),
              ),
            ),
          );
        }

        final header = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final col in cols) categoryHeader(col),
            cell(
              w: netW,
              h: headerH,
              bg: headerBg,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 10),
              child: label(loc.matrixNet),
            ),
            cell(
              w: 8,
              h: headerH,
              bg: headerBg,
              padding: EdgeInsets.zero,
              child: const SizedBox(),
            ),
          ],
        );

        final body = Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final col in cols)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final day in days)
                    amountCell(
                      byDayCat[day]?[col.id] ?? 0,
                      catW,
                      income: col.isIncome,
                    ),
                ],
              ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final day in days) netCell(dayNet[day]!, rowH),
              ],
            ),
            const SizedBox(width: 8),
          ],
        );

        final footer = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final col in cols) categoryFooter(col),
            netCell(grandNet, footerH, bg: footerBg),
            cell(
              w: 8,
              h: footerH,
              bg: footerBg,
              padding: EdgeInsets.zero,
              child: const SizedBox(),
            ),
          ],
        );

        return Padding(
          padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ColoredBox(
              color: surfaceColor,
              child: _StickyTable(
                dayBg: bgColor,
                dayHeader: dayHeader,
                dayBody: dayBody,
                dayFooter: dayFooter,
                header: header,
                body: body,
                footer: footer,
              ),
            ),
          ),
        );
      },
    );
  }

  void _showDayDetails(
    BuildContext context,
    int day,
    List<HistoryExpenseModel> records,
    AppLocalizations loc,
    String locale, {
    required Color surfaceColor,
    required Color mainText,
  }) {
    final dayRecords = records.where((r) => r.date.day == day).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final map = {for (final c in categories) c.id: c};
    final net = dayRecords.fold<double>(0, (s, r) => s + _signed(r));

    showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) {
        return Dialog(
          backgroundColor: surfaceColor,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420, maxHeight: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    DateFormat(
                      'd MMMM y',
                      locale,
                    ).format(DateTime(year, month, day)),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: mainText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${net >= 0 ? '+' : '−'}${Money.format(net.abs(), locale, symbol: currencySymbol)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color:
                          net >= 0 ? LuminaColors.success : LuminaColors.error,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: dayRecords.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final r = dayRecords[i];
                        final cat = map[_keyOf(r)];
                        final income = r.type == TransactionType.income;
                        final title = r.productName.trim().isNotEmpty
                            ? CategoryEntity.localizedNote(
                                r.productName,
                                r.categoryId,
                                loc,
                              )
                            : (cat?.localizedName(loc) ?? loc.otherCategory);
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            cat?.icon ?? Icons.receipt_long_rounded,
                            color: cat?.color ?? LuminaColors.primary,
                          ),
                          title: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: mainText),
                          ),
                          trailing: Text(
                            '${income ? '+' : '−'}${Money.format(r.price, locale, symbol: currencySymbol)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ],
                              color: income
                                  ? LuminaColors.success
                                  : LuminaColors.error,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Header and "Total" row stay in place; the days scroll between them.
/// Sideways, the header and footer follow the body.
class _StickyTable extends StatefulWidget {
  const _StickyTable({
    required this.dayBg,
    required this.dayHeader,
    required this.dayBody,
    required this.dayFooter,
    required this.header,
    required this.body,
    required this.footer,
  });

  final Color dayBg;
  final Widget dayHeader;
  final Widget dayBody;
  final Widget dayFooter;
  final Widget header;
  final Widget body;
  final Widget footer;

  @override
  State<_StickyTable> createState() => _StickyTableState();
}

class _StickyTableState extends State<_StickyTable> {
  final _body = ScrollController();
  final _header = ScrollController();
  final _footer = ScrollController();

  @override
  void initState() {
    super.initState();
    _body.addListener(_sync);
  }

  void _sync() {
    final offset = _body.offset;
    for (final c in [_header, _footer]) {
      if (!c.hasClients) continue;
      final target = offset.clamp(0.0, c.position.maxScrollExtent);
      if (c.offset != target) c.jumpTo(target);
    }
  }

  @override
  void dispose() {
    _body
      ..removeListener(_sync)
      ..dispose();
    _header.dispose();
    _footer.dispose();
    super.dispose();
  }

  Widget _row(Widget day, Widget rest, ScrollController controller,
      {bool scrollable = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ColoredBox(color: widget.dayBg, child: day),
        Expanded(
          child: SingleChildScrollView(
            controller: controller,
            scrollDirection: Axis.horizontal,
            physics: scrollable
                ? const ClampingScrollPhysics()
                : const NeverScrollableScrollPhysics(),
            child: rest,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _row(widget.dayHeader, widget.header, _header),
        Flexible(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: _row(widget.dayBody, widget.body, _body, scrollable: true),
          ),
        ),
        _row(widget.dayFooter, widget.footer, _footer),
      ],
    );
  }
}
