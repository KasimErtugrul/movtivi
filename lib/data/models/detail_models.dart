import 'media_models.dart';

/// tmdb-proxy `detail` cevabı.
class CastMember {
  const CastMember({required this.id, required this.name, this.character, this.photoPath});

  final int id;
  final String name;
  final String? character;
  final String? photoPath;

  String? get photoUrl => tmdbImage(photoPath, size: 'w185');

  factory CastMember.fromJson(Json j) => CastMember(
        id: (j['id'] as num).toInt(),
        name: j['name'] as String? ?? '',
        character: j['character'] as String?,
        photoPath: j['photo'] as String?,
      );
}

class WatchProvider {
  const WatchProvider({required this.id, required this.name, this.logoPath});

  final int id;
  final String name;
  final String? logoPath;

  String? get logoUrl => tmdbImage(logoPath, size: 'w92');

  factory WatchProvider.fromJson(Json j) => WatchProvider(
        id: (j['id'] as num).toInt(),
        name: j['name'] as String? ?? '',
        logoPath: j['logo'] as String?,
      );
}

class WatchInfo {
  const WatchInfo({
    this.link,
    this.flatrate = const [],
    this.rent = const [],
    this.buy = const [],
    this.free = const [],
    this.ads = const [],
    this.attribution = 'JustWatch',
  });

  final String? link;
  final List<WatchProvider> flatrate;
  final List<WatchProvider> rent;
  final List<WatchProvider> buy;
  final List<WatchProvider> free;
  final List<WatchProvider> ads;

  /// Platform bilgisi gösterilen ekranda bu atıf da gösterilmeli.
  final String attribution;

  static List<WatchProvider> _list(Object? v) => asJsonList(v).map(WatchProvider.fromJson).toList();

  factory WatchInfo.fromJson(Json j) => WatchInfo(
        link: j['link'] as String?,
        flatrate: _list(j['flatrate']),
        rent: _list(j['rent']),
        buy: _list(j['buy']),
        free: _list(j['free']),
        ads: _list(j['ads']),
        attribution: j['attribution'] as String? ?? 'JustWatch',
      );
}

class MediaDetail {
  const MediaDetail({
    required this.id,
    required this.type,
    required this.title,
    this.originalTitle,
    this.tagline,
    this.overview,
    this.overviewIsFallback = false,
    this.posterPath,
    this.backdropPath,
    this.genres = const [],
    this.releaseDate,
    this.runtime,
    this.seasons,
    this.episodes,
    this.status,
    this.voteAverage = 0,
    this.voteCount = 0,
    this.certification,
    this.cast = const [],
    this.directors = const [],
    this.trailerYoutubeKey,
    this.watch = const WatchInfo(),
  });

  final int id;
  final MediaType type;
  final String title;
  final String? originalTitle;
  final String? tagline;
  final String? overview;

  /// true ise özet İngilizce gelmiştir.
  final bool overviewIsFallback;
  final String? posterPath;
  final String? backdropPath;
  final List<({int id, String name})> genres;
  final DateTime? releaseDate;
  final int? runtime;
  final int? seasons;
  final int? episodes;
  final String? status;
  final double voteAverage;
  final int voteCount;
  final String? certification;
  final List<CastMember> cast;

  /// Filmde yönetmenler, dizide yaratıcılar.
  final List<String> directors;
  final String? trailerYoutubeKey;
  final WatchInfo watch;

  String? get posterUrl => tmdbImage(posterPath, size: 'w500');
  String? get backdropUrl => tmdbImage(backdropPath, size: 'w1280');
  Uri? get trailerUrl => trailerYoutubeKey == null
      ? null
      : Uri.parse('https://www.youtube.com/watch?v=$trailerYoutubeKey');

  factory MediaDetail.fromJson(Json j) => MediaDetail(
        id: (j['id'] as num).toInt(),
        type: MediaType.parse(j['m']),
        title: j['title'] as String? ?? '',
        originalTitle: j['original_title'] as String?,
        tagline: j['tagline'] as String?,
        overview: j['overview'] as String?,
        overviewIsFallback: j['overview_is_fallback'] as bool? ?? false,
        posterPath: j['poster_path'] as String?,
        backdropPath: j['backdrop_path'] as String?,
        genres: asJsonList(j['genres'])
            .map((g) => (id: (g['id'] as num).toInt(), name: g['name'] as String))
            .toList(),
        releaseDate: DateTime.tryParse(j['release_date'] as String? ?? ''),
        runtime: (j['runtime'] as num?)?.toInt(),
        seasons: (j['seasons'] as num?)?.toInt(),
        episodes: (j['episodes'] as num?)?.toInt(),
        status: j['status'] as String?,
        voteAverage: (j['vote_average'] as num?)?.toDouble() ?? 0,
        voteCount: (j['vote_count'] as num?)?.toInt() ?? 0,
        certification: j['certification'] as String?,
        cast: asJsonList(j['cast']).map(CastMember.fromJson).toList(),
        directors: (j['directors'] as List? ?? const []).whereType<String>().toList(),
        trailerYoutubeKey: j['trailer_youtube'] as String?,
        watch: j['watch'] == null ? const WatchInfo() : WatchInfo.fromJson(asJson(j['watch'])),
      );
}
