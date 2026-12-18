import 'package:flutter_test/flutter_test.dart';
import 'package:lumina/features/home_widget/home_widget_sync.dart';
import 'package:lumina/features/transactions/domain/entities/history_expense.dart';

HistoryExpense _r(DateTime date, double price, {String type = 'expense'}) {
  return HistoryExpense(
    id: '${date.toIso8601String()}_$price',
    date: date,
    productName: '',
    price: price,
    isSynced: false,
    category: 'cat_food',
    type: type,
  );
}

void main() {
  test('splits this month\'s expenses into before today and today', () {
    final p = HomeWidgetPayload.from(
      records: [
        _r(DateTime(2026, 12, 18, 8), 85),
        _r(DateTime(2026, 12, 17, 19), 180),
        _r(DateTime(2026, 12, 1, 10), 1000),
        _r(DateTime(2026, 11, 30, 10), 5000), // last month
        _r(DateTime(2026, 12, 6, 10), 42000, type: 'income'),
        _r(DateTime(2026, 12, 10, 10), 300, type: 'transfer'),
      ],
      limit: 35000,
      now: DateTime(2026, 12, 18, 9),
    );
    expect(p.spentToday, 85);
    expect(p.spentBeforeToday, 1180);
    expect(p.toStorage(), {
      'lw_date': '2026-12-18',
      'lw_limit': '35000.00',
      'lw_spent_before': '1180.00',
      'lw_spent_today': '85.00',
    });
  });
}
