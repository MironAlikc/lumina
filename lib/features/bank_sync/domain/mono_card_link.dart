/// A Monobank card connected to a Lumina account, with its sync progress.
class MonoCardLink {
  const MonoCardLink({
    required this.cardId,
    required this.accountId,
    required this.pan,
    this.lastSync,
    this.lastRequest,
    this.gap,
  });

  factory MonoCardLink.fromMap(Map<dynamic, dynamic> m) {
    final from = _date(m['gapFrom']);
    final to = _date(m['gapTo']);
    return MonoCardLink(
      cardId: m['cardId'] as String,
      accountId: m['accountId'] as String,
      pan: m['pan'] as String,
      lastSync: _date(m['lastSync']),
      lastRequest: _date(m['lastRequest']),
      gap: from == null || to == null ? null : (from: from, to: to),
    );
  }

  final String cardId;

  /// Lumina account that receives the operations.
  final String accountId;

  /// "•• 1234" for display.
  final String pan;
  final DateTime? lastSync;

  /// Successful or not: cards take turns by this time.
  final DateTime? lastRequest;

  /// Older part of the statement that did not fit into one request and is
  /// still to be loaded.
  final ({DateTime from, DateTime to})? gap;

  MonoCardLink requested(DateTime at) => MonoCardLink(
        cardId: cardId,
        accountId: accountId,
        pan: pan,
        lastSync: lastSync,
        lastRequest: at,
        gap: gap,
      );

  MonoCardLink synced({
    required DateTime? lastSync,
    required ({DateTime from, DateTime to})? gap,
  }) =>
      MonoCardLink(
        cardId: cardId,
        accountId: accountId,
        pan: pan,
        lastSync: lastSync,
        lastRequest: lastRequest,
        gap: gap,
      );

  Map<String, Object?> toMap() => {
        'cardId': cardId,
        'accountId': accountId,
        'pan': pan,
        'lastSync': lastSync?.millisecondsSinceEpoch,
        'lastRequest': lastRequest?.millisecondsSinceEpoch,
        'gapFrom': gap?.from.millisecondsSinceEpoch,
        'gapTo': gap?.to.millisecondsSinceEpoch,
      };

  static DateTime? _date(Object? ms) =>
      ms is int ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
}
