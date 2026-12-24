import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lumina/core/database/hive_client.dart';
import 'package:lumina/features/bank_sync/domain/mono_card_link.dart';

/// Where the Monobank connection lives.
/// The token gives read access to the user's bank statement, so it goes to
/// the OS keychain / keystore — never to Hive, backups or logs.
class MonobankStore {
  MonobankStore({FlutterSecureStorage? secure})
      : _secure = secure ?? const FlutterSecureStorage();

  static const _tokenKey = 'monobank_token';
  static const cardsKey = 'mono_cards';
  static const _lastCallKey = 'mono_last_call_ms';

  final FlutterSecureStorage _secure;

  Box<dynamic> get _box => Hive.box<dynamic>(HiveClient.settingsBox);

  Future<String?> readToken() => _secure.read(key: _tokenKey);
  Future<void> writeToken(String token) =>
      _secure.write(key: _tokenKey, value: token);

  List<MonoCardLink> get cards => [
        for (final m in (_box.get(cardsKey) as List? ?? const []))
          MonoCardLink.fromMap(m as Map),
      ];

  Future<void> saveCards(List<MonoCardLink> cards) =>
      _box.put(cardsKey, [for (final c in cards) c.toMap()]);

  /// Does nothing if the card was disconnected in the meantime.
  Future<void> updateCard(MonoCardLink card) => saveCards([
        for (final c in cards) c.cardId == card.cardId ? card : c,
      ]);

  DateTime? get lastCall {
    final v = _box.get(_lastCallKey);
    return v is int ? DateTime.fromMillisecondsSinceEpoch(v) : null;
  }

  Future<void> setLastCall(DateTime t) =>
      _box.put(_lastCallKey, t.millisecondsSinceEpoch);

  /// Forgets the connection. Imported records and accounts stay.
  Future<void> clear() async {
    await _secure.delete(key: _tokenKey);
    await _box.deleteAll([cardsKey, _lastCallKey]);
  }
}
