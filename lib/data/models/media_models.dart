/// Feed, "Tümünü gör" ve arama modelleri.
typedef Json = Map<String, dynamic>;

Json asJson(Object? v) => Map<String, dynamic>.from(v as Map);

List<Json> asJsonList(Object? v) => (v as List? ?? const []).map(asJson).toList();

List<int> asIntList(Object? v) =>
    (v as List? ?? const []).whereType<num>().map((e) => e.toInt()).toList();

enum MediaType {
  movie,
  tv;

  static MediaType parse(Object? v) => v == 'tv' ? MediaType.tv : MediaType.movie;
}

enum MediaFilter { all, movie, tv }

enum SectionLayout {
  posterRow('poster_row'),
  backdropRow('backdrop_row'),
  top10('top10'),
  hero('hero'),
  compact('compact');

  const SectionLayout(this.key);
  final String key;

  static SectionLayout? tryParse(Object? v) {
    for (final l in values) {
      if (l.key == v) return l;
    }
    return null;
  }
}

/// Veritabanında yalnızca path tutulur, URL burada kurulur.
String? tmdbImage(String? path, {String size = 'w342'}) =>
    path == null ? null : 'https://image.tmdb.org/t/p/$size$path';

class MediaCard {
  const MediaCard({
    required this.id,
    required this.type,
    required this.title,
    this.posterPath,
    this.backdropPath,
    this.voteAverage = 0,
    this.year,
    this.genreIds = const [],
  });

  final int id;
  final MediaType type;
  final String title;
  final String? posterPath;
  final String? backdropPath;
  final double voteAverage;
  final int? year;
  final List<int> genreIds;

  String? get posterUrl => tmdbImage(posterPath);
  String? get backdropUrl => tmdbImage(backdropPath, size: 'w780');

  factory MediaCard.fromJson(Json j) => MediaCard(
        id: (j['id'] as num).toInt(),
        type: MediaType.parse(j['m']),
        title: j['t'] as String? ?? '',
        posterPath: j['p'] as String?,
        backdropPath: j['b'] as String?,
        voteAverage: (j['v'] as num?)?.toDouble() ?? 0,
        year: (j['y'] as num?)?.toInt(),
        genreIds: asIntList(j['g']),
      );
}

class HomeSection {
  const HomeSection({
    required this.slug,
    required this.title,
    this.subtitle,
    required this.layout,
    required this.mediaType,
    required this.pinned,
    required this.items,
  });

  final String slug;
  final String title;
  final String? subtitle;
  final SectionLayout layout;

  /// 'movie' | 'tv' | 'mixed'
  final String mediaType;
  final bool pinned;
  final List<MediaCard> items;

  /// Bilinmeyen layout gelirse null döner; bölüm atlanır.
  static HomeSection? tryFromJson(Json j) {
    final layout = SectionLayout.tryParse(j['layout']);
    if (layout == null) return null;
    return HomeSection(
      slug: j['slug'] as String,
      title: j['title'] as String,
      subtitle: j['subtitle'] as String?,
      layout: layout,
      mediaType: j['media_type'] as String,
      pinned: j['pinned'] as bool? ?? false,
      items: asJsonList(j['items']).map(MediaCard.fromJson).toList(),
    );
  }
}

class HomeFeed {
  const HomeFeed({
    required this.sections,
    required this.total,
    required this.nextOffset,
    required this.hasMore,
    required this.raw,
    this.generatedAt,
  });

  static const supportedVersion = 1;

  final List<HomeSection> sections;
  final int total;
  final int nextOffset;
  final bool hasMore;
  final DateTime? generatedAt;

  /// Diske cache için: jsonEncode(raw) sakla, HomeFeed.fromJson ile geri yükle.
  final Json raw;

  factory HomeFeed.fromJson(Json j) {
    final rawSections = asJsonList(j['sections']);
    final version = (j['version'] as num?)?.toInt() ?? supportedVersion;
    return HomeFeed(
      sections: version > supportedVersion
          ? const []
          : rawSections.map(HomeSection.tryFromJson).whereType<HomeSection>().toList(),
      total: (j['total'] as num?)?.toInt() ?? 0,
      // Atlanan bölümler sayfalamayı kaydırmasın diye ham sayı kullanılır.
      nextOffset: ((j['offset'] as num?)?.toInt() ?? 0) + rawSections.length,
      hasMore: j['has_more'] as bool? ?? false,
      generatedAt: DateTime.tryParse(j['generated_at'] as String? ?? ''),
      raw: j,
    );
  }
}

class ListPage {
  const ListPage({
    required this.slug,
    required this.title,
    this.subtitle,
    required this.mediaType,
    required this.total,
    required this.nextOffset,
    required this.hasMore,
    required this.items,
  });

  final String slug;
  final String title;
  final String? subtitle;
  final String mediaType;
  final int total;
  final int nextOffset;
  final bool hasMore;
  final List<MediaCard> items;

  factory ListPage.fromJson(Json j, {required int limit}) => ListPage(
        slug: j['slug'] as String,
        title: j['title'] as String,
        subtitle: j['subtitle'] as String?,
        mediaType: j['media_type'] as String,
        total: (j['total'] as num).toInt(),
        // Gizlenen içerikler yüzünden items limitten az olabilir.
        nextOffset: (j['offset'] as num).toInt() + limit,
        hasMore: j['has_more'] as bool,
        items: asJsonList(j['items']).map(MediaCard.fromJson).toList(),
      );
}

class SearchPage {
  const SearchPage({required this.page, required this.totalPages, required this.results});

  final int page;
  final int totalPages;
  final List<MediaCard> results;

  /// Proxy en fazla 10 sayfa verir.
  bool get hasMore => page < totalPages && page < 10;

  factory SearchPage.fromJson(Json j) => SearchPage(
        page: (j['page'] as num?)?.toInt() ?? 1,
        totalPages: (j['total_pages'] as num?)?.toInt() ?? 1,
        results: asJsonList(j['results']).map(MediaCard.fromJson).toList(),
      );
}
