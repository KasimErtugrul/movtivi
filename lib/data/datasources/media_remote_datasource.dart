import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/detail_models.dart';
import '../models/media_models.dart';
import '../models/user_models.dart';
import 'supabase_guard.dart';

abstract class MediaRemoteDataSource {
  Future<HomeFeed> getHomeFeed({MediaFilter filter, int offset, int limit});

  /// Liste yoksa veya kapalıysa null.
  Future<ListPage?> getListItems(String slug, {int offset, int limit});

  Future<MediaDetail> getDetail(MediaType type, int id);
  Future<SearchPage> search(String query, {int page});
  Future<List<Genre>> getGenres();
  Future<List<StreamingProvider>> getProviders({String region});
}

class SupabaseMediaDataSource implements MediaRemoteDataSource {
  SupabaseMediaDataSource(this._sb, this._session);

  final SupabaseClient _sb;
  final SessionDataSource _session;
  List<Genre>? _genres;

  @override
  Future<HomeFeed> getHomeFeed({
    MediaFilter filter = MediaFilter.all,
    int offset = 0,
    int limit = 8,
  }) async {
    await _session.trySession();
    return guard(() async {
      final res = await _sb.rpc('get_home_feed', params: {
        'p_media': filter.name,
        'p_offset': offset,
        'p_limit': limit.clamp(1, 20),
      });
      return HomeFeed.fromJson(asJson(res));
    });
  }

  @override
  Future<ListPage?> getListItems(String slug, {int offset = 0, int limit = 30}) async {
    await _session.trySession();
    final size = limit.clamp(1, 60);
    return guard(() async {
      final res = await _sb.rpc('get_list_items', params: {
        'p_slug': slug,
        'p_offset': offset,
        'p_limit': size,
      });
      return res == null ? null : ListPage.fromJson(asJson(res), limit: size);
    });
  }

  @override
  Future<MediaDetail> getDetail(MediaType type, int id) async {
    final data = await _proxy({'action': 'detail', 'media_type': type.name, 'id': id});
    return guard(() async => MediaDetail.fromJson(data));
  }

  /// Arama kutusunda 300-500 ms debounce uygula (dakikada 60 istek sınırı).
  @override
  Future<SearchPage> search(String query, {int page = 1}) async {
    final q = query.trim();
    if (q.length < 2) return const SearchPage(page: 1, totalPages: 1, results: []);
    final data = await _proxy({'action': 'search', 'q': q, 'page': page});
    return guard(() async => SearchPage.fromJson(data));
  }

  /// Uygulama açık kaldığı sürece bellekte tutulur.
  @override
  Future<List<Genre>> getGenres() async {
    final cached = _genres;
    if (cached != null) return cached;

    final genres = await guard<List<Genre>>(() async {
      final rows = await _sb.from('genres').select('media_type, id, name_tr');
      return rows.map(Genre.fromJson).toList();
    });
    _genres = genres;
    return genres;
  }

  @override
  Future<List<StreamingProvider>> getProviders({String region = 'TR'}) => guard(() async {
        final rows = await _sb
            .from('providers')
            .select('media_type, provider_id, name, logo_path, display_priority')
            .eq('region', region)
            .order('display_priority', ascending: true);
        return rows.map(StreamingProvider.fromJson).toList();
      });

  Future<Json> _proxy(Json body) async {
    await _session.ensureSession(); // tmdb-proxy oturum ister
    return guard(() async {
      final res = await _sb.functions.invoke('tmdb-proxy', body: body);
      return asJson(res.data);
    });
  }
}