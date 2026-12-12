import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

enum DataErrorType { unauthorized, rateLimited, notFound, badRequest, server, timeout, unknown }

class DataException implements Exception {
  const DataException(this.type, [this.message]);

  final DataErrorType type;
  final String? message;

  @override
  String toString() => 'DataException(${type.name}): $message';
}

/// Tüm Supabase çağrıları buradan geçer; dışarıya yalnızca DataException çıkar.
Future<T> guard<T>(Future<T> Function() run) async {
  try {
    return await run().timeout(const Duration(seconds: 30));
  } on DataException {
    rethrow;
  } on FunctionException catch (e) {
    final type = switch (e.status) {
      400 => DataErrorType.badRequest,
      401 || 403 => DataErrorType.unauthorized,
      404 => DataErrorType.notFound,
      429 => DataErrorType.rateLimited,
      >= 500 => DataErrorType.server,
      _ => DataErrorType.unknown,
    };
    throw DataException(type, e.details?.toString());
  } on AuthException catch (e) {
    throw DataException(DataErrorType.unauthorized, e.message);
  } on PostgrestException catch (e) {
    throw DataException(DataErrorType.server, e.message);
  } on TimeoutException {
    throw const DataException(DataErrorType.timeout, 'İstek zaman aşımına uğradı');
  } catch (e) {
    // Ağ hataları ve beklenmeyen cevap biçimi
    throw DataException(DataErrorType.unknown, e.toString());
  }
}

/// Anonim oturum. Aynı anda gelen çağrılar tek giriş isteğini paylaşır.
class SessionDataSource {
  SessionDataSource(this._sb);

  final SupabaseClient _sb;
  Future<void>? _pending;

  String? get userId => _sb.auth.currentUser?.id;

  Future<String> ensureSession() async {
    if (_sb.auth.currentSession == null) {
      _pending ??= guard<void>(() async {
        await _sb.auth.signInAnonymously();
      }).whenComplete(() => _pending = null);
      await _pending;
    }
    final id = userId;
    if (id == null) throw const DataException(DataErrorType.unauthorized, 'Oturum açılamadı');
    return id;
  }

  /// Oturumsuz da çalışan çağrılar (feed, liste) için: giriş başarısızsa devam et.
  Future<void> trySession() async {
    try {
      await ensureSession();
    } on DataException {
      // Kişiselleştirme olmadan devam edilir.
    }
  }
}
