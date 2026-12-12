// lib/data/repositories/media_repository.dart
import 'dart:async';
import 'dart:collection';
import 'dart:math';

import '../datasources/local/card_cache_data_source.dart';
import '../datasources/local/feed_cache_data_source.dart';
import '../datasources/media_remote_datasource.dart';
import '../datasources/supabase_guard.dart';
import '../models/detail_models.dart';
import '../models/media_models.dart';
import '../models/user_models.dart';

abstract class MediaRepository {
  /// Feed çeker; ilk sayfayı (offset == 0) offline-first için diske yazar.
  Future<HomeFeed> getHomeFeed({MediaFilter filter, int offset, int limit});

  /// Son kaydedilen ilk sayfayı diskten okur; cache yoksa null.
  HomeFeed? cachedFeed(MediaFilter filter);

  /// Liste yoksa veya kapalıysa null.
  Future<ListPage?> getListItems(String slug, {int offset, int limit});

  Future<MediaDetail> getDetail(MediaType type, int id);
  Future<SearchPage> search(String query, {int page});
  Future<List<Genre>> getGenres();
  Future<List<StreamingProvider>> getProviders({String region});

  /// Tek kart bilgisi: önce cache, yoksa detay (rateLimited'de tekrar dener).
  /// notFound olanlar null döner.
  Future<MediaCard?> getCard(MediaType type, int id);

  /// Kitaplık kartları: cache'te olmayanlar `getDetail` ile tamamlanır.
  /// 20'lik gruplar halinde, en fazla 3 eşzamanlı istek; `rateLimited`
  /// gelirse bekleyip tekrar dener, `notFound` olanlar null döner (atlanır).
  /// Hiçbir kart gelmezse ilk `DataException` yeniden fırlatılır.
  Future<List<MediaCard?>> getCards(List<({MediaType type, int id})> keys);
}

class SupabaseMediaRepository implements MediaRepository {
  SupabaseMediaRepository(this._remote, this._feedCache, this._cardCache);

  final MediaRemoteDataSource _remote;
  final FeedCacheDataSource _feedCache;
  final CardCacheDataSource _cardCache;

  /// Kitaplık detay istekleri için eşzamanlılık sınırı (tmdb-proxy: 60 istek/dk).
  final _limiter = _ConcurrencyLimiter(3);

  /// Sınır aşılırsa bekleyip tekrar deneme gecikmeleri.
  static const _retryDelays = [Duration(seconds: 5), Duration(seconds: 15)];

  static const _detailBatchSize = 20;

  @override
  Future<HomeFeed> getHomeFeed({
    MediaFilter filter = MediaFilter.all,
    int offset = 0,
    int limit = 8,
  }) async {
    final feed = await _remote.getHomeFeed(filter: filter, offset: offset, limit: limit);
    if (offset == 0) _feedCache.save(filter, feed);
    return feed;
  }

  @override
  HomeFeed? cachedFeed(MediaFilter filter) => _feedCache.load(filter);

  @override
  Future<ListPage?> getListItems(String slug, {int offset = 0, int limit = 30}) =>
      _remote.getListItems(slug, offset: offset, limit: limit);

  @override
  Future<MediaDetail> getDetail(MediaType type, int id) => _remote.getDetail(type, id);

  @override
  Future<SearchPage> search(String query, {int page = 1}) => _remote.search(query, page: page);

  @override
  Future<List<Genre>> getGenres() => _remote.getGenres();

  @override
  Future<List<StreamingProvider>> getProviders({String region = 'TR'}) =>
      _remote.getProviders(region: region);

  @override
  Future<MediaCard?> getCard(MediaType type, int id) async {
    final cached = _cardCache.get(type, id);
    if (cached != null) return cached;
    final card = await _resolveCardWithRetry(type, id);
    if (card != null) _cardCache.put(card);
    return card;
  }

  @override
  Future<List<MediaCard?>> getCards(List<({MediaType type, int id})> keys) async {
    final results = List<MediaCard?>.filled(keys.length, null, growable: false);
    final missing = <int>[];
    for (var i = 0; i < keys.length; i++) {
      final cached = _cardCache.get(keys[i].type, keys[i].id);
      if (cached == null) {
        missing.add(i);
      } else {
        results[i] = cached;
      }
    }

    DataException? firstError;
    for (var start = 0; start < missing.length; start += _detailBatchSize) {
      final batch = missing.sublist(start, min(start + _detailBatchSize, missing.length));
      DataException? batchError;
      await Future.wait(batch.map((index) async {
        final key = keys[index];
        try {
          final card = await _resolveCardWithRetry(key.type, key.id);
          if (card != null) {
            _cardCache.put(card);
            results[index] = card;
          }
        } on DataException catch (e) {
          // notFound dışındaki hatalar toplanır; tamamen boş sonuçta fırlatılır.
          batchError ??= e;
        }
      }));
      firstError ??= batchError;
    }

    if (firstError != null && results.every((card) => card == null)) throw firstError;
    return results;
  }

  Future<MediaCard?> _resolveCardWithRetry(MediaType type, int id) async {
    var attempt = 0;
    while (true) {
      try {
        return await _resolveCard(type, id);
      } on DataException catch (e) {
        if (e.type == DataErrorType.rateLimited && attempt < _retryDelays.length) {
          await Future<void>.delayed(_retryDelays[attempt]);
          attempt++;
          continue;
        }
        rethrow;
      }
    }
  }

  /// notFound → null (listede atlanır), diğer hatalar yukarı taşınır.
  Future<MediaCard?> _resolveCard(MediaType type, int id) async {
    try {
      await _limiter.acquire();
      try {
        final detail = await _remote.getDetail(type, id);
        return _cardFromDetail(detail);
      } finally {
        _limiter.release();
      }
    } on DataException catch (e) {
      if (e.type == DataErrorType.notFound) return null;
      rethrow;
    }
  }

  static MediaCard _cardFromDetail(MediaDetail detail) => MediaCard(
        id: detail.id,
        type: detail.type,
        title: detail.title,
        posterPath: detail.posterPath,
        backdropPath: detail.backdropPath,
        voteAverage: detail.voteAverage,
        year: detail.releaseDate?.year,
      );
}

/// Eşzamanlı erişimi `max` isteyle sınırlayan basit semafor.
class _ConcurrencyLimiter {
  _ConcurrencyLimiter(this.max);

  final int max;
  int _active = 0;
  final ListQueue<Completer<void>> _waiters = ListQueue();

  Future<void> acquire() {
    if (_active < max) {
      _active++;
      return Future.value();
    }
    final completer = Completer<void>();
    _waiters.addLast(completer);
    return completer.future;
  }

  void release() {
    if (_waiters.isNotEmpty) {
      _waiters.removeFirst().complete();
    } else if (_active > 0) {
      _active--;
    }
  }
}