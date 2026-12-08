// Money input & formatting: an error here is worse than a crash in a
// finance app, so the parsing rules are pinned down explicitly.
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lumina/core/utils/money.dart';
import 'package:lumina/features/transactions/presentation/widgets/quick_add/amount_display.dart';

void main() {
  // Group separators differ by locale (ru/uk use a no-break space),
  // so expectations are built from the real locale symbols.
  final ruGroup = NumberFormat.decimalPattern('ru').symbols.GROUP_SEP;
  final ukGroup = NumberFormat.decimalPattern('uk').symbols.GROUP_SEP;

  group('Money.parse', () {
    test('plain and decimal numbers', () {
      expect(Money.parse('2000'), 2000);
      expect(Money.parse('12.5'), 12.5);
      expect(Money.parse('12,5'), 12.5);
    });

    test('spaces and no-break spaces are ignored', () {
      expect(Money.parse('1 500'), 1500);
      expect(Money.parse('1 500,50'), 1500.5);
    });

    test('a single comma with 3 digits after it is a thousands separator', () {
      expect(Money.parse('1,500'), 1500);
    });

    test('mixed separators: the last one is the decimal point', () {
      expect(Money.parse('1.500,25'), 1500.25);
      expect(Money.parse('1,500.25'), 1500.25);
      expect(Money.parse('12.345.678'), 12345678);
    });

    test('rounds to cents and hides float noise', () {
      expect(Money.parse('10.129'), 10.13);
      expect(Money.round2(0.1 + 0.2), 0.3);
    });

    test('rejects garbage instead of guessing', () {
      expect(Money.parse(''), isNull);
      expect(Money.parse('   '), isNull);
      expect(Money.parse('abc'), isNull);
    });
  });

  group('Money.format', () {
    test('whole amounts have no fraction', () {
      expect(Money.format(1500, 'ru'), '1${ruGroup}500');
      expect(Money.format(1500, 'en'), '1,500');
    });

    test('fractional amounts always show two digits', () {
      expect(Money.format(1500.5, 'ru'), '1${ruGroup}500,50');
      expect(Money.format(0.1, 'en'), '0.10');
    });

    test('symbol is appended with a space', () {
      expect(Money.format(200, 'uk', symbol: '₴'), '200 ₴');
      expect(Money.format(20000, 'uk', symbol: '₴'), '20${ukGroup}000 ₴');
    });
  });

  group('AmountDisplay.formatInput (keypad)', () {
    test('groups thousands while typing', () {
      expect(AmountDisplay.formatInput('1500', 'ru'), '1${ruGroup}500');
      expect(AmountDisplay.formatInput('1500', 'en'), '1,500');
    });

    test('shows the locale decimal separator and keeps what was typed', () {
      expect(AmountDisplay.formatInput('1500.5', 'ru'), '1${ruGroup}500,5');
      expect(AmountDisplay.formatInput('12.', 'ru'), '12,');
      expect(AmountDisplay.formatInput('12.05', 'en'), '12.05');
    });

    test('empty input shows zero', () {
      expect(AmountDisplay.formatInput('', 'ru'), '0');
      expect(AmountDisplay.formatInput('0', 'ru'), '0');
    });
  });
}
