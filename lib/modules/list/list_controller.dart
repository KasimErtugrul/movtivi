// lib/modules/list/list_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/errors/data_error_messages.dart';
import '../../data/datasources/supabase_guard.dart';
import '../../data/models/media_models.dart';
import '../../data/repositories/media_repository.dart';

/// "Tümünü gör" listesi: grid + sonsuz kaydırma.
/// Repository'de liste disk cache'i yoktur; sayfalar controller belleğinde
/// tutulur, ilk açılışta ağ gerekir.
class ListController extends GetxController {
  ListController(this._repo, {required this.slug, required String initialTitle})
      : _initialTitle = initialTitle;

  final MediaRepository _repo;

  final String slug;
  final String _initialTitle;

  // Durum
  final title = Rxn<String>();
  final subtitle = Rxn<String>();
  final items = <MediaCard>[].obs;
  final firstLoadInProgress = false.obs;
  final firstLoadError = Rxn<String>();
  final loadingMore = false.obs;
  final moreError = Rxn<String>();

  /// Liste veritabanında yok ya da kapalı (getListItems null döner).
  final listMissing = false.obs;

  // Sonsuz kaydırma
  final scrollController = ScrollController();

  int _nextOffset = 0;
  bool _hasMore = false;
  final _seq = <String, int>{};

  static const _loadMoreThreshold = 600.0;
  static const _pageSize = 30;

  bool get hasContent => items.isNotEmpty;
  bool get hasMore => _hasMore;
  String get displayTitle => title.value ?? _initialTitle;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    loadFirstPage();
  }

  @override
  void onClose() {
    scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.onClose();
  }

  void _onScroll() {
    if (moreError.value != null) return; // hata durumunda manuel "Tekrar dene"
    if (scrollController.position.extentAfter < _loadMoreThreshold) loadMore();
  }

  /// İlk sayfa. Pull-to-refresh'te [keepContent] ile mevcut içerik ekranda
  /// kalır, taze veri gelince değişir; hata/ilk açılışta shimmer gösterilir.
  Future<void> loadFirstPage({bool keepContent = false}) async {
    const scope = 'first';
    final seq = _bump(scope);
    firstLoadError.value = null;
    listMissing.value = false;
    _nextOffset = 0;
    _hasMore = false;

    if (!keepContent || items.isEmpty) {
      items.clear();
      firstLoadInProgress.value = true;
    }

    try {
      final page = await _repo.getListItems(slug, offset: 0, limit: _pageSize);
      if (!_isLive(scope, seq)) return;
      if (page == null) {
        items.clear();
        listMissing.value = true;
        return;
      }
      _applyPage(page, replace: true);
    } on DataException catch (e) {
      if (!_isLive(scope, seq)) return;
      if (!keepContent || items.isEmpty) {
        firstLoadError.value = DataErrorMessages.fromError(e);
      } else {
        // Pull-to-refresh başarısız: mevcut liste ekranda kalır, kullanıcı
        // yine de bilgilendirilir.
        Get.snackbar(
          'İçerik güncellenemedi',
          'İnternet bağlantınızı kontrol edin. Mevcut liste ekranda gösteriliyor.',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(12),
        );
      }
    } finally {
      if (_isLive(scope, seq)) firstLoadInProgress.value = false;
    }
  }

  Future<void> loadMore() async {
    if (!_hasMore || loadingMore.value || firstLoadInProgress.value || listMissing.value) {
      return;
    }
    const scope = 'more';
    final seq = _bump(scope);
    moreError.value = null;
    loadingMore.value = true;
    try {
      final page = await _repo.getListItems(slug, offset: _nextOffset, limit: _pageSize);
      if (!_isLive(scope, seq)) return;
      if (page != null) _applyPage(page, replace: false);
    } on DataException catch (e) {
      if (!_isLive(scope, seq)) return;
      moreError.value = DataErrorMessages.fromError(e);
    } finally {
      if (_isLive(scope, seq)) loadingMore.value = false;
    }
  }

  void _applyPage(ListPage page, {required bool replace}) {
    if (replace) {
      items
        ..clear()
        ..addAll(page.items);
    } else {
      items.addAll(page.items);
    }
    title.value = page.title;
    subtitle.value = page.subtitle;
    _nextOffset = page.nextOffset;
    _hasMore = page.hasMore;
  }

  int _bump(String scope) => _seq[scope] = (_seq[scope] ?? 0) + 1;

  bool _isLive(String scope, int seq) => _seq[scope] == seq;
}