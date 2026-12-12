// lib/modules/settings/settings_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/errors/data_error_messages.dart';
import '../../data/datasources/local/prefs_cache_data_source.dart';
import '../../data/datasources/supabase_guard.dart';
import '../../data/models/user_models.dart';
import '../../data/repositories/media_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../home/home_controller.dart';

/// Aynı isimli film/dizi türleri birleştirilir; kaydederken tüm ID'ler
/// gönderilir (onboarding ile aynı kural).
typedef GenreGroup = ({String name, List<int> ids});

class SettingsController extends GetxController {
  SettingsController(this._mediaRepo, this._userRepo, this._prefsCache);

  final MediaRepository _mediaRepo;
  final UserRepository _userRepo;
  final PrefsCacheDataSource _prefsCache;

  // Durum
  final loading = false.obs;
  final loadError = Rxn<String>();
  final saving = false.obs;
  final genres = <GenreGroup>[].obs;
  final selectedNames = <String>[].obs;

  int get selectedCount => selectedNames.length;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    if (loading.value) return;
    loading.value = true;
    loadError.value = null;
    try {
      final all = await _mediaRepo.getGenres();
      genres.value = _mergeByName(all);

      List<int> favorites;
      try {
        favorites = (await _userRepo.getPrefs()).favoriteGenres;
      } on DataException {
        // Sunucudan tercih okunamadıysa yerel cache ile devam et.
        favorites = _prefsCache.favoriteGenres();
      }
      _markSelected(favorites);
    } on DataException catch (e) {
      loadError.value = DataErrorMessages.fromError(e);
    } finally {
      loading.value = false;
    }
  }

  void toggle(String name) {
    if (selectedNames.contains(name)) {
      selectedNames.remove(name);
    } else {
      selectedNames.add(name);
    }
  }

  /// Kaydet: seçilen türlerin TÜM ID'leri (film + dizi) sunucuya yazılır,
  /// yerel cache güncellenir ve ana sayfa yenilenir (favori türler bölüm
  /// sırasını etkiler).
  Future<void> save() async {
    if (saving.value) return;
    saving.value = true;
    try {
      final ids = <int>{};
      for (final group in genres) {
        if (selectedNames.contains(group.name)) ids.addAll(group.ids);
      }
      await _userRepo.saveFavoriteGenres(ids.toList());
      // Ana sayfayı yenile (HomeController yaşıyorsa).
      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().loadFirstPage();
      }
      Get.snackbar(
        'Kaydedildi',
        'Favori türleriniz güncellendi. Ana sayfa tercihlerinize göre yenileniyor.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(12),
      );
    } on DataException catch (e) {
      Get.snackbar(
        'Tercihler kaydedilemedi',
        DataErrorMessages.fromError(e),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(12),
      );
    } finally {
      saving.value = false;
    }
  }

  List<GenreGroup> _mergeByName(List<Genre> all) {
    final byName = <String, List<int>>{};
    for (final genre in all) {
      byName.putIfAbsent(genre.name, () => []).add(genre.id);
    }
    return byName.entries
        .map((entry) => (name: entry.key, ids: entry.value.toSet().toList()))
        .toList();
  }

  void _markSelected(List<int> favoriteIds) {
    final ids = favoriteIds.toSet();
    for (final group in genres) {
      if (group.ids.any(ids.contains) && !selectedNames.contains(group.name)) {
        selectedNames.add(group.name);
      }
    }
  }
}