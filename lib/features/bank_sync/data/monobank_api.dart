import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:lumina/features/bank_sync/domain/mono_models.dart';

abstract class MonobankException implements Exception {
  const MonobankException();
}

/// Token is wrong, revoked or lacks statement permission (401/403).
class MonobankAuthException extends MonobankException {
  const MonobankAuthException();
}

/// More than 1 request per 60 s for this token (429).
class MonobankRateLimitException extends MonobankException {
  const MonobankRateLimitException();
}

/// No connection, timeout or an unexpected server answer.
class MonobankNetworkException extends MonobankException {
  const MonobankNetworkException([this.details]);
  final Object? details;
}

/// Thin client for the personal Monobank API.
/// Limits (both endpoints): 1 request / 60 s per token; a statement covers
/// at most 31 days + 1 hour and returns at most 500 items, newest first.
class MonobankApi {
  MonobankApi({http.Client? client}) : _client = client ?? http.Client();

  static const _base = 'https://api.monobank.ua';
  static const minInterval = Duration(seconds: 60);
  static const maxStatementSpan = Duration(days: 31);
  static const pageSize = 500;
  static const _timeout = Duration(seconds: 20);

  final http.Client _client;

  Future<List<MonoAccount>> clientInfo(String token) async {
    final json = await _get('/personal/client-info', token);
    if (json is! Map<String, dynamic>) {
      throw const MonobankNetworkException('bad client-info');
    }
    return [
      for (final a in (json['accounts'] as List? ?? const []))
        MonoAccount.fromJson(a as Map<String, dynamic>),
    ];
  }

  Future<List<MonoStatementItem>> statement(
    String token, {
    required String accountId,
    required DateTime from,
    required DateTime to,
  }) async {
    final f = from.millisecondsSinceEpoch ~/ 1000;
    final t = to.millisecondsSinceEpoch ~/ 1000;
    final json = await _get('/personal/statement/$accountId/$f/$t', token);
    if (json is! List) throw const MonobankNetworkException('bad statement');
    return [
      for (final i in json) MonoStatementItem.fromJson(i as Map<String, dynamic>),
    ];
  }

  Future<Object?> _get(String path, String token) async {
    final http.Response res;
    try {
      res = await _client
          .get(Uri.parse('$_base$path'), headers: {'X-Token': token})
          .timeout(_timeout);
    } on TimeoutException catch (e) {
      throw MonobankNetworkException(e);
    } on SocketException catch (e) {
      throw MonobankNetworkException(e);
    } on http.ClientException catch (e) {
      throw MonobankNetworkException(e);
    }

    switch (res.statusCode) {
      case 200:
        try {
          return jsonDecode(utf8.decode(res.bodyBytes));
        } on FormatException catch (e) {
          throw MonobankNetworkException(e);
        }
      case 401 || 403:
        throw const MonobankAuthException();
      case 429:
        throw const MonobankRateLimitException();
      default:
        throw MonobankNetworkException('HTTP ${res.statusCode}');
    }
  }
}
