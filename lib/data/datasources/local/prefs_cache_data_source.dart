// lib/data/datasources/local/prefs_cache_data_source.dart
import 'package:get_storage/get_storage.dart';

/// Küçük tercih verileri: onboarding görüldü mü, favori tür ID'leri.
class PrefsCacheDataSource {
  PrefsCacheDataSource(this._box);

  final GetStorage _box;

  static const _onboardingKey = 'onboarding_seen';
  static const _favoriteGenresKey = 'favorite_genres';

  bool get onboardingSeen => _box.read<bool>(_onboardingKey) ?? false;

  void setOnboardingSeen() => _box.write(_onboardingKey, true);

  List<int> favoriteGenres() {
    final raw = _box.read<List>(_favoriteGenresKey);
    if (raw == null) return const [];
    return raw.whereType<num>().map((e) => e.toInt()).toList();
  }

  void saveFavoriteGenres(List<int> genreIds) =>
      _box.write(_favoriteGenresKey, genreIds.toSet().toList());
}