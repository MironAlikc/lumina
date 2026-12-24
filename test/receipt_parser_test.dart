import 'package:flutter_test/flutter_test.dart';
import 'package:lumina/features/receipts/data/services/fiscal_qr_service.dart';
import 'package:lumina/features/receipts/data/services/receipt_parser.dart';

void main() {
  test('reads shop, date, total and items from recognised rows', () {
    // Real output of Apple Vision for a rendered receipt, misreads included.
    final r = ReceiptParser.parse('''
ТОВ "СІЛЬПО-ФУД"
Хліб житній 32,50 А
Молоко 2,5% 900г 45,90 А
кава мелена 189,00 А
СУМА 267,40 ІРН
ПДВ А 20% 44,57
24.12.2025 14:05:10''');

    expect(r.merchant, 'ТОВ "СІЛЬПО-ФУД"');
    expect(r.date, DateTime(2025, 12, 24, 14, 5, 10));
    expect(r.total, 267.4);
    expect(
      [for (final l in r.lines) (l.name, l.price)],
      [('Хліб житній', 32.5), ('Молоко 2,5% 900г', 45.9), ('кава мелена', 189)],
    );
  });

  test('fiscal QR gives the exact amount and time', () {
    final r = FiscalQrService.parse(
      'https://cabinet.tax.gov.ua/cashregs/check'
      '?id=1&fn=4000000001&sm=1267.40&date=20251224&time=1405',
    );
    expect(r?.amount, 1267.4);
    expect(r?.date, DateTime(2025, 12, 24, 14, 5));
  });

  test('other QR codes are rejected', () {
    expect(FiscalQrService.parse('https://example.com/?sum=10'), isNull);
  });
}
