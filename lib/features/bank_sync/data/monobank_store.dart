import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lumina/core/database/hive_client.dart';

/// Where the Monobank connection lives.
/// The token gives read access to the user's bank statement, so it goes to
/// the OS keychain / keystore — never to Hive, backups or logs.
class MonobankStore {
  MonobankStore({FlutterSecureStorage? secure})
      : _secure = secure ?? const FlutterSecureStorage();

  static const _tokenKey = 'monobank_token';
  static const _monoAccountKey = 'mono_account_id';
  static const _luminaAccountKey = 'mono_lumina_account_id';
  static const _panKey = 'mono_pan';
  static const _lastSyncKey = 'mono_last_sync_ms';
  static const _lastCallKey = 'mono_last_call_ms';

  final FlutterSecureStorage _secure;

  Box<dynamic> get _box => Hive.box<dynamic>(HiveClient.settingsBox);

  Future<String?> readToken() => _secure.read(key: _tokenKey);
  Future<void> writeToken(String token) =>
      _secure.write(key: _tokenKey, value: token);

  String? get monoAccountId => _box.get(_monoAccountKey) as String?;
  String? get luminaAccountId => _box.get(_luminaAccountKey) as String?;
  String? get pan => _box.get(_panKey) as String?;

  DateTime? get lastSync => _ms(_lastSyncKey);
  DateTime? get lastCall => _ms(_lastCallKey);

  DateTime? _ms(String key) {
    final v = _box.get(key);
    return v is int ? DateTime.fromMillisecondsSinceEpoch(v) : null;
  }

  Future<void> saveLink({
    required String monoAccountId,
    required String luminaAccountId,
    required String pan,
  }) =>
      _box.putAll({
        _monoAccountKey: monoAccountId,
        _luminaAccountKey: luminaAccountId,
        _panKey: pan,
      });

  Future<void> setLastSync(DateTime t) =>
      _box.put(_lastSyncKey, t.millisecondsSinceEpoch);
  Future<void> setLastCall(DateTime t) =>
      _box.put(_lastCallKey, t.millisecondsSinceEpoch);

  /// Forgets the connection. Imported records and the account stay.
  Future<void> clear() async {
    await _secure.delete(key: _tokenKey);
    await _box.deleteAll([
      _monoAccountKey,
      _luminaAccountKey,
      _panKey,
      _lastSyncKey,
      _lastCallKey,
    ]);
  }
}
