// lib/modules/onboarding/onboarding_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../core/errors/data_error_messages.dart';
import '../../data/datasources/local/prefs_cache_data_source.dart';
import '../../data/datasources/supabase_guard.dart';
import '../../data/models/user_models.dart';
import '../../data/repositories/media_repository.dart';
import '../../data/repositories/user_repository.dart';

/// Aynı isimli film/dizi türleri birleştirilir; kaydederken tüm ID'ler gönderilir.
typedef GenreGroup = ({String name, List<int> ids});

class OnboardingController extends GetxController {
  OnboardingController(this._mediaRepo, this._userRepo, this._prefsCache);

  final MediaRepository _mediaRepo;
  final UserRepository _userRepo;
  final PrefsCacheDataSource _prefsCache;

  final loading = false.obs;
  final loadError = Rxn<String>();
  final saving = false.obs;
  final genres = <GenreGroup>[].obs;
  final selectedNames = <String>[].obs;

  int get selectedCount => selectedNames.length;

  @override
  void onInit() {
    super.onInit();
    loadGenres();
  }

  Future<void> loadGenres() async {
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

  /// "Devam": seçilen türlerin TÜM ID'leri (film + dizi) kaydedilir.
  Future<void> saveAndContinue() async {
    if (saving.value) return;
    saving.value = true;
    try {
      final ids = <int>{};
      for (final group in genres) {
        if (selectedNames.contains(group.name)) ids.addAll(group.ids);
      }
      await _userRepo.saveFavoriteGenres(ids.toList());
    } on DataException {
      // Kayıt başarısız olsa da akışı bloklamıyoruz; Ayarlar'dan tekrar
      // kaydedilebilir. Ana sayfa ilk açılışında zaten taze veri çeker.
      Get.snackbar(
        'Tercihler kaydedilemedi',
        'İnternet bağlantınızı kontrol edin. Ayarlar bölümünden tekrar deneyebilirsiniz.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(12),
      );
    } finally {
      _prefsCache.setOnboardingSeen();
      Get.offNamed(AppRoutes.main);
    }
  }

  void skip() {
    _prefsCache.setOnboardingSeen();
    Get.offNamed(AppRoutes.main);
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
      if (group.ids.any(ids.contains)) selectedNames.add(group.name);
    }
  }
}
