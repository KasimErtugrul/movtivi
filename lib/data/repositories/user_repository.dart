// lib/data/repositories/user_repository.dart
import '../datasources/local/card_cache_data_source.dart';
import '../datasources/local/prefs_cache_data_source.dart';
import '../datasources/user_remote_datasource.dart';
import '../models/media_models.dart';
import '../models/user_models.dart';

abstract class UserRepository {
  Future<UserPrefs> getPrefs();

  /// Sunucuya kaydeder ve yerel cache'i günceller.
  Future<void> saveFavoriteGenres(List<int> genreIds);

  /// Son kaydedilen favori türler (çevrimdışı hızlı yükleme için).
  List<int> cachedFavoriteGenres();

  Future<List<UserMediaEntry>> getUserMedia(
    UserMediaStatus status, {
    int offset,
    int limit,
  });

  /// Detay ekranı için: bu içerikte hangi işaretler var?
  Future<Set<UserMediaStatus>> getStatuses(MediaType type, int tmdbId);

  /// İşareti günceller. Çağıran taraf, işaretleme anında [saveCard] ile kart
  /// bilgisini de saklamalıdır (kitaplıkta poster/başlık göstermek için).
  Future<void> setStatus(MediaType type, int tmdbId, UserMediaStatus status, bool enabled);

  /// İşaretleme anında kart bilgisini yerelde saklar (`type:id` anahtarıyla).
  void saveCard(MediaCard card);
}

class SupabaseUserRepository implements UserRepository {
  SupabaseUserRepository(this._remote, this._cardCache, this._prefsCache);

  final UserRemoteDataSource _remote;
  final CardCacheDataSource _cardCache;
  final PrefsCacheDataSource _prefsCache;

  @override
  Future<UserPrefs> getPrefs() => _remote.getPrefs();

  @override
  Future<void> saveFavoriteGenres(List<int> genreIds) async {
    await _remote.saveFavoriteGenres(genreIds);
    _prefsCache.saveFavoriteGenres(genreIds);
  }

  @override
  List<int> cachedFavoriteGenres() => _prefsCache.favoriteGenres();

  @override
  Future<List<UserMediaEntry>> getUserMedia(
    UserMediaStatus status, {
    int offset = 0,
    int limit = 30,
  }) =>
      _remote.getUserMedia(status, offset: offset, limit: limit);

  @override
  Future<Set<UserMediaStatus>> getStatuses(MediaType type, int tmdbId) =>
      _remote.getStatuses(type, tmdbId);

  @override
  Future<void> setStatus(MediaType type, int tmdbId, UserMediaStatus status, bool enabled) =>
      _remote.setStatus(type, tmdbId, status, enabled);

  @override
  void saveCard(MediaCard card) => _cardCache.put(card);
}