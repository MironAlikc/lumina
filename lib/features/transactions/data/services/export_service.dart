import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:intl/intl.dart';
import 'package:lumina/features/categories/data/models/custom_category_model.dart';
import 'package:lumina/features/categories/domain/entities/category_entity.dart';
import 'package:lumina/features/transactions/domain/entities/history_expense.dart';
import 'package:lumina/l10n/app_localizations.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExportEmptyException implements Exception {
  const ExportEmptyException();
}

class ExportService {
  ExportService._();

  /// Returns true when the user actually shared or saved the file
  /// (false if the share sheet was dismissed).
  static Future<bool> exportMonthToCSV(
    List<HistoryExpense> records,
    List<CustomCategory> categories,
    int month,
    int year,
    AppLocalizations loc, {
    Rect? sharePositionOrigin,
  }) async {
    final monthRecords = records
        .where((r) => r.date.month == month && r.date.year == year)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (monthRecords.isEmpty) throw const ExportEmptyException();

    final byId = {for (final c in categories) c.id: c};
    final amountFormat = NumberFormat('0.00', loc.localeName);
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');

    final buffer = StringBuffer()
      ..writeln(
        [
          loc.exportColId,
          loc.exportColDate,
          loc.exportColName,
          loc.exportColCategory,
          loc.exportColAmount,
          loc.exportColType,
        ].map(_cell).join(';'),
      );

    for (final r in monthRecords) {
      final category =
          byId[r.category]?.localizedName(loc) ?? loc.exportNoCategory;
      final type = switch (r.type) {
        'income' => loc.incomeType,
        'transfer' => loc.transfer,
        _ => loc.expense,
      };

      buffer.writeln(
        [
          _cell(r.id),
          _cell(dateFormat.format(r.date)),
          _cell(
            CategoryEntity.localizedNote(r.productName, r.category, loc),
          ),
          _cell(category),
          amountFormat.format(r.price),
          _cell(type),
        ].join(';'),
      );
    }

    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/lumina_report_${year}_${month.toString().padLeft(2, '0')}.csv';
    await File(path).writeAsBytes([
      0xEF,
      0xBB,
      0xBF,
      ...utf8.encode(buffer.toString()),
    ]);

    final result = await Share.shareXFiles(
      [XFile(path, mimeType: 'text/csv')],
      subject: loc.exportShareText('$month', '$year'),
      sharePositionOrigin: sharePositionOrigin,
    );
    return result.status != ShareResultStatus.dismissed;
  }

  static String _cell(String value) {
    var s = value.replaceAll(RegExp(r'[\r\n]+'), ' ');
    if (s.isNotEmpty && '=+-@\t'.contains(s[0])) s = "'$s";
    return '"${s.replaceAll('"', '""')}"';
  }
}
