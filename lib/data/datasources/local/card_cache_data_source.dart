// lib/data/datasources/local/card_cache_data_source.dart
import 'package:get_storage/get_storage.dart';

import '../../models/media_models.dart';

/// Kitaplık kartları için yerel bilgi deposu: `type:id` → başlık/poster/backdrop.
/// İşaretleme anında doldurulur; cache'te olmayanlar `getDetail` ile
/// tamamlanıp buraya yazılır.
class CardCacheDataSource {
  CardCacheDataSource(this._box);

  final GetStorage _box;

  static const _prefix = 'card_';

  String _key(MediaType type, int id) => '$_prefix${type.name}:$id';

  MediaCard? get(MediaType type, int id) {
    final raw = _box.read(_key(type, id));
    if (raw is! Map) return null;
    try {
      return MediaCard.fromJson(asJson(raw));
    } catch (_) {
      return null;
    }
  }

  void put(MediaCard card) {
    _box.write(_key(card.type, card.id), {
      'm': card.type.name,
      'id': card.id,
      't': card.title,
      'p': card.posterPath,
      'b': card.backdropPath,
      'v': card.voteAverage,
      'y': card.year,
    });
  }
}