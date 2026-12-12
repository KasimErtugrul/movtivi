import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/media_models.dart';
import '../models/user_models.dart';
import 'supabase_guard.dart';

abstract class UserRemoteDataSource {
  Future<UserPrefs> getPrefs();
  Future<void> saveFavoriteGenres(List<int> genreIds);

  Future<List<UserMediaEntry>> getUserMedia(UserMediaStatus status, {int offset, int limit});

  /// Detay ekranı için: bu içerikte hangi işaretler var?
  Future<Set<UserMediaStatus>> getStatuses(MediaType type, int tmdbId);

  Future<void> setStatus(MediaType type, int tmdbId, UserMediaStatus status, bool enabled);
}

class SupabaseUserDataSource implements UserRemoteDataSource {
  SupabaseUserDataSource(this._sb, this._session);

  final SupabaseClient _sb;
  final SessionDataSource _session;

  @override
  Future<UserPrefs> getPrefs() async {
    final uid = await _session.ensureSession();
    return guard(() async {
      final row = await _sb
          .from('user_prefs')
          .select('favorite_genres, region')
          .eq('user_id', uid)
          .maybeSingle();
      return row == null ? const UserPrefs() : UserPrefs.fromJson(row);
    });
  }

  @override
  Future<void> saveFavoriteGenres(List<int> genreIds) async {
    final uid = await _session.ensureSession();
    await guard<void>(() async {
      await _sb.from('user_prefs').upsert({
        'user_id': uid,
        'favorite_genres': genreIds.toSet().toList(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, onConflict: 'user_id');
    });
  }

  @override
  Future<List<UserMediaEntry>> getUserMedia(
    UserMediaStatus status, {
    int offset = 0,
    int limit = 30,
  }) async {
    final uid = await _session.ensureSession();
    return guard(() async {
      final rows = await _sb
          .from('user_media')
          .select('media_type, tmdb_id, status, created_at')
          .eq('user_id', uid)
          .eq('status', status.name)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);
      return rows.map(UserMediaEntry.fromJson).toList();
    });
  }

  @override
  Future<Set<UserMediaStatus>> getStatuses(MediaType type, int tmdbId) async {
    final uid = await _session.ensureSession();
    return guard(() async {
      final rows = await _sb
          .from('user_media')
          .select('status')
          .eq('user_id', uid)
          .eq('media_type', type.name)
          .eq('tmdb_id', tmdbId);
      return rows
          .map((r) => UserMediaStatus.tryParse(r['status']))
          .whereType<UserMediaStatus>()
          .toSet();
    });
  }

  @override
  Future<void> setStatus(
    MediaType type,
    int tmdbId,
    UserMediaStatus status,
    bool enabled,
  ) async {
    final uid = await _session.ensureSession();
    final row = <String, Object>{
      'user_id': uid,
      'media_type': type.name,
      'tmdb_id': tmdbId,
      'status': status.name,
    };
    await guard<void>(() async {
      if (enabled) {
        await _sb.from('user_media').upsert(
              row,
              onConflict: 'user_id,media_type,tmdb_id,status',
              ignoreDuplicates: true,
            );
      } else {
        await _sb.from('user_media').delete().match(row);
      }
    });
  }
}
