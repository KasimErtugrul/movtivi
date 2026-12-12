// lib/modules/library/library_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/errors/data_error_messages.dart';
import '../../data/datasources/supabase_guard.dart';
import '../../data/models/media_models.dart';
import '../../data/models/user_models.dart';
import '../../data/repositories/media_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../main_shell/main_shell_controller.dart';

/// Kitaplık controller'ı: İzleyeceklerim / İzlediklerim / Favoriler / Gizlenenler.
///
/// `getUserMedia` yalnızca `type + tmdbId` döndürdüğü için poster/başlık
/// kartları `MediaRepository.getCards` ile tamamlanır (cache → detay,
/// 3 eşzamanlı istek, rateLimited'de bekleyip tekrar; notFound atlanır).
/// Bu mantığın tamamı repository içinde olduğundan controller yalnızca
/// `getCards` çağırır.
class LibraryController extends GetxController {
  LibraryController(this._userRepo, this._mediaRepo);

  final UserRepository _userRepo;
  final MediaRepository _mediaRepo;

  /// Sekmeler `UserMediaStatus.values` sırasıyla eşleşir:
  /// watchlist, watched, favorite, hidden.
  static const tabStatuses = UserMediaStatus.values;

  static const _pageSize = 30;
  static const _loadMoreThreshold = 600.0;

  // Durum (durum başına)
  final selectedTab = 0.obs;
  final firstLoadInProgress = <UserMediaStatus, RxBool>{};
  final firstLoadError = <UserMediaStatus, Rxn<String>>{};
  final loadingMore = <UserMediaStatus, RxBool>{};
  final moreError = <UserMediaStatus, Rxn<String>>{};

  /// Tamamlanmış kartlar (notFound olanlar atlanmış).
  final cards = <UserMediaStatus, RxList<MediaCard>>{};

  /// Her sekmenin kendi kaydırma kontrolü (sayfalama için).
  final scrollControllers = <UserMediaStatus, ScrollController>{};

  final _scrollListeners = <UserMediaStatus, VoidCallback>{};
  final _loaded = <UserMediaStatus>{};
  final _busy = <UserMediaStatus>{};
  final _nextOffset = <UserMediaStatus, int>{};
  final _hasMore = <UserMediaStatus, bool>{};

  @override
  void onInit() {
    super.onInit();
    for (final status in tabStatuses) {
      firstLoadInProgress[status] = false.obs;
      firstLoadError[status] = Rxn<String>();
      loadingMore[status] = false.obs;
      moreError[status] = Rxn<String>();
      cards[status] = <MediaCard>[].obs;
      // Listener referansı saklanır; onClose'da removeListener için gerekli.
      _scrollListeners[status] = () => _onScroll(status);
      scrollControllers[status] = ScrollController()
        ..addListener(_scrollListeners[status]!);
    }
    // Ana kabukta Kitaplık sekmesi yeniden gösterildiğinde sessiz yenileme:
    // detay ekranında yapılan işaretlemeler buraya yansısın.
    if (Get.isRegistered<MainShellController>()) {
      ever<int>(Get.find<MainShellController>().index, _onShellTabChanged);
    }
  }

  @override
  void onClose() {
    for (final status in tabStatuses) {
      scrollControllers[status]
        ?..removeListener(_scrollListeners[status]!)
        ..dispose();
    }
    super.onClose();
  }

  /// Sekme değişti: henüz yüklenmemişse yükle.
  void setTab(int index) {
    selectedTab.value = index;
    final status = tabStatuses[index];
    if (!_loaded.contains(status)) loadFirstPage(status);
  }

  /// Kitaplık sekmesi yeniden görünür oldu. Yüklü sekmeyi sessizce yenile;
  /// hata olursa mevcut liste ekranda kalır ve kullanıcı bilgilendirilir.
  void _onShellTabChanged(int index) {
    if (index != 2) return;
    final status = tabStatuses[selectedTab.value];
    if (_loaded.contains(status) && !_busy.contains(status)) {
      loadFirstPage(status, silent: true);
    }
  }

  /// İlk sayfa (pull-to-refresh dahil). [silent] true ise mevcut içerik
  /// ekranda kalır, yükleme göstergesi döndürülmez.
  Future<void> loadFirstPage(UserMediaStatus status, {bool silent = false}) async {
    if (_busy.contains(status)) return;
    _busy.add(status);
    if (!silent) {
      firstLoadError[status]!.value = null;
      if (cards[status]!.isEmpty) firstLoadInProgress[status]!.value = true;
    }
    try {
      final entries = await _userRepo.getUserMedia(status, offset: 0, limit: _pageSize);
      final resolved = await _mediaRepo.getCards(
        entries.map((e) => (type: e.type, id: e.tmdbId)).toList(),
      );
      // notFound → null: listede atlanır.
      cards[status]!.assign(resolved.whereType<MediaCard>() as MediaCard);
      _nextOffset[status] = entries.length;
      _hasMore[status] = entries.length == _pageSize;
      _loaded.add(status);
    } on DataException catch (e) {
      if (!silent && cards[status]!.isEmpty) {
        firstLoadError[status]!.value = DataErrorMessages.fromError(e);
      } else {
        Get.snackbar(
          'Kitaplık güncellenemedi',
          DataErrorMessages.fromError(e),
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(12),
        );
      }
    } finally {
      _busy.remove(status);
      if (!silent) firstLoadInProgress[status]!.value = false;
    }
  }

  Future<void> loadMore(UserMediaStatus status) async {
    if (_hasMore[status] != true ||
        loadingMore[status]!.value ||
        firstLoadInProgress[status]!.value ||
        _busy.contains(status)) {
      return;
    }
    _busy.add(status);
    loadingMore[status]!.value = true;
    moreError[status]!.value = null;
    try {
      final entries = await _userRepo.getUserMedia(
        status,
        offset: _nextOffset[status]!,
        limit: _pageSize,
      );
      final resolved = await _mediaRepo.getCards(
        entries.map((e) => (type: e.type, id: e.tmdbId)).toList(),
      );
      cards[status]!.addAll(resolved.whereType<MediaCard>());
      _nextOffset[status] = _nextOffset[status]! + entries.length;
      _hasMore[status] = entries.length == _pageSize;
    } on DataException catch (e) {
      moreError[status]!.value = DataErrorMessages.fromError(e);
    } finally {
      _busy.remove(status);
      loadingMore[status]!.value = false;
    }
  }

  void _onScroll(UserMediaStatus status) {
    if (moreError[status]!.value != null) return;
    final controller = scrollControllers[status]!;
    if (controller.hasClients &&
        controller.position.extentAfter < _loadMoreThreshold) {
      loadMore(status);
    }
  }
}