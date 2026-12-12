// lib/data/datasources/local/feed_cache_data_source.dart
import 'dart:convert';

import 'package:get_storage/get_storage.dart';

import '../../models/media_models.dart';

/// Feed ilk sayfasının disk cache'i (offline-first).
/// Her [MediaFilter] için ayrı anahtar; `jsonEncode(feed.raw)` saklanır,
/// okurken `HomeFeed.fromJson` ile geri kurulur.
class FeedCacheDataSource {
  FeedCacheDataSource(this._box);

  final GetStorage _box;

  static const _prefix = 'feed_cache_';

  /// Cache yoksa veya içerik bozuksa null döner.
  HomeFeed? load(MediaFilter filter) {
    final raw = _box.read<String>('$_prefix${filter.name}');
    if (raw == null || raw.isEmpty) return null;
    try {
      return HomeFeed.fromJson(asJson(jsonDecode(raw)));
    } catch (_) {
      // Bozuk cache sessizce yok sayılır, ağdan taze veri çekilir.
      return null;
    }
  }

  void save(MediaFilter filter, HomeFeed feed) {
    _box.write('$_prefix${filter.name}', jsonEncode(feed.raw));
  }
}