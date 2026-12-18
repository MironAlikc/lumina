/// Monobank personal API models (only the fields Lumina uses).
/// Amounts come in minor units (kopecks); spending is negative.
class MonoAccount {
  const MonoAccount({
    required this.id,
    required this.balance,
    required this.currencyCode,
    required this.maskedPan,
    required this.type,
  });

  factory MonoAccount.fromJson(Map<String, dynamic> j) => MonoAccount(
        id: j['id'] as String,
        balance: (j['balance'] as num).toInt(),
        currencyCode: (j['currencyCode'] as num).toInt(),
        maskedPan: [
          for (final p in (j['maskedPan'] as List? ?? const [])) '$p',
        ],
        type: '${j['type'] ?? ''}',
      );

  final String id;

  /// Minor units.
  final int balance;

  /// ISO 4217 numeric: 980 UAH, 840 USD, 978 EUR.
  final int currencyCode;
  final List<String> maskedPan;

  /// black, white, platinum, iron, fop, yellow, eAid…
  final String type;

  /// "•• 1234" for display.
  String get shortPan {
    if (maskedPan.isEmpty) return type;
    final pan = maskedPan.first;
    return '•• ${pan.substring(pan.length >= 4 ? pan.length - 4 : 0)}';
  }
}

class MonoStatementItem {
  const MonoStatementItem({
    required this.id,
    required this.time,
    required this.description,
    required this.mcc,
    required this.amount,
    required this.balance,
    this.comment,
  });

  factory MonoStatementItem.fromJson(Map<String, dynamic> j) =>
      MonoStatementItem(
        id: j['id'] as String,
        time: (j['time'] as num).toInt(),
        description: '${j['description'] ?? ''}',
        mcc: (j['mcc'] as num?)?.toInt() ?? 0,
        amount: (j['amount'] as num).toInt(),
        balance: (j['balance'] as num?)?.toInt() ?? 0,
        comment: j['comment'] as String?,
      );

  final String id;

  /// Unix seconds.
  final int time;
  final String description;
  final int mcc;

  /// Minor units in the account currency; negative = spending.
  final int amount;

  /// Account balance right after this operation, minor units.
  final int balance;
  final String? comment;
}
