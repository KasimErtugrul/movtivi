import 'media_models.dart';

/// `genres` tablosu.
class Genre {
  const Genre({required this.type, required this.id, required this.name});

  final MediaType type;
  final int id;
  final String name;

  factory Genre.fromJson(Json j) => Genre(
        type: MediaType.parse(j['media_type']),
        id: (j['id'] as num).toInt(),
        name: j['name_tr'] as String,
      );
}

/// `providers` tablosu.
class StreamingProvider {
  const StreamingProvider({
    required this.type,
    required this.id,
    required this.name,
    this.logoPath,
    required this.displayPriority,
  });

  final MediaType type;
  final int id;
  final String name;
  final String? logoPath;
  final int displayPriority;

  String? get logoUrl => tmdbImage(logoPath, size: 'w92');

  factory StreamingProvider.fromJson(Json j) => StreamingProvider(
        type: MediaType.parse(j['media_type']),
        id: (j['provider_id'] as num).toInt(),
        name: j['name'] as String,
        logoPath: j['logo_path'] as String?,
        displayPriority: (j['display_priority'] as num?)?.toInt() ?? 999,
      );
}

/// `user_prefs` tablosu.
class UserPrefs {
  const UserPrefs({this.favoriteGenres = const [], this.region = 'TR'});

  final List<int> favoriteGenres;
  final String region;

  factory UserPrefs.fromJson(Json j) => UserPrefs(
        favoriteGenres: asIntList(j['favorite_genres']),
        region: j['region'] as String? ?? 'TR',
      );
}

enum UserMediaStatus {
  watchlist,
  watched,
  favorite,
  hidden;

  static UserMediaStatus? tryParse(Object? v) {
    for (final s in values) {
      if (s.name == v) return s;
    }
    return null;
  }
}

/// `user_media` satırı. Tabloda yalnızca kimlik tutulur (başlık/poster yok).
class UserMediaEntry {
  const UserMediaEntry({
    required this.type,
    required this.tmdbId,
    required this.status,
    required this.createdAt,
  });

  final MediaType type;
  final int tmdbId;
  final UserMediaStatus status;
  final DateTime createdAt;

  factory UserMediaEntry.fromJson(Json j) => UserMediaEntry(
        type: MediaType.parse(j['media_type']),
        tmdbId: (j['tmdb_id'] as num).toInt(),
        status: UserMediaStatus.tryParse(j['status'])!,
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}
