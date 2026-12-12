// lib/modules/home/home_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/errors/data_error_messages.dart';
import '../../core/utils/formatters.dart';
import '../../data/datasources/supabase_guard.dart';
import '../../data/models/media_models.dart';
import '../../data/repositories/media_repository.dart';

class HomeController extends GetxController {
  HomeController(this._repo);

  final MediaRepository _repo;

  // Durum
  final filter = MediaFilter.all.obs;
  final _feedSections = <HomeSection>[].obs;
  final _hiddenKeys = <String>[].obs;
  final firstLoadInProgress = false.obs;
  final firstLoadError = Rxn<String>();
  final loadingMore = false.obs;
  final moreError = Rxn<String>();

  // Sonsuz kaydırma
  final scrollController = ScrollController();

  int _nextOffset = 0;
  bool _hasMore = false;
  bool _staleNoticeShown = false;
  final _seq = <String, int>{};

  static const _loadMoreThreshold = 600.0;

  bool get hasContent => _feedSections.isNotEmpty;
  bool get hasMore => _hasMore;

  /// Gizlenen / izlenen içerikler çıkarılmış bölüm listesi.
  /// Değişiklik _hiddenKeys üzerinde olduğundan Obx otomatik yeniden kurulur.
  List<HomeSection> get sections {
    final hidden = _hiddenKeys;
    return _feedSections
        .map((section) {
          final items = hidden.isEmpty
              ? section.items
              : section.items
                  .where((m) => !hidden.contains(Formatters.mediaKey(m.type.name, m.id)))
                  .toList();
          if (items.length == section.items.length) return section;
          return HomeSection(
            slug: section.slug,
            title: section.title,
            subtitle: section.subtitle,
            layout: section.layout,
            mediaType: section.mediaType,
            pinned: section.pinned,
            items: items,
          );
        })
        .where((section) => section.items.isNotEmpty)
        .toList();
  }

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

  void setFilter(MediaFilter value) {
    if (filter.value == value) return;
    filter.value = value;
    loadFirstPage();
  }

  /// İlk sayfa: cache varsa hemen göster ve arkada yenile; yoksa shimmer.
  /// Yenileme hata verirse cache ekranda kalır.
  Future<void> loadFirstPage() async {
    final current = filter.value;
    final scope = 'first:${current.name}';
    final seq = _bump(scope);
    firstLoadError.value = null;

    final cached = _repo.cachedFeed(current);
    if (cached != null && cached.sections.isNotEmpty) {
      _applyFeed(cached, append: false);
    } else {
      _feedSections.clear();
      _nextOffset = 0;
      _hasMore = false;
      firstLoadInProgress.value = true;
    }

    try {
      final feed = await _repo.getHomeFeed(filter: current, offset: 0);
      // Filtre hızlı değiştiyse / yeni bir istek açıldıysa eski cevabı yok say.
      if (!_isLive(scope, seq) || current != filter.value) return;
      _applyFeed(feed, append: false);
    } on DataException catch (e) {
      if (!_isLive(scope, seq) || current != filter.value) return;
      if (_feedSections.isNotEmpty) {
        _showStaleNotice();
      } else {
        firstLoadError.value = DataErrorMessages.fromError(e);
      }
    } finally {
      if (_isLive(scope, seq)) firstLoadInProgress.value = false;
    }
  }

  Future<void> loadMore() async {
    if (!_hasMore || loadingMore.value || firstLoadInProgress.value) return;
    final current = filter.value;
    final scope = 'more:${current.name}';
    final seq = _bump(scope);
    moreError.value = null;
    loadingMore.value = true;
    try {
      final feed = await _repo.getHomeFeed(filter: current, offset: _nextOffset);
      if (!_isLive(scope, seq) || current != filter.value) return;
      _applyFeed(feed, append: true);
    } on DataException catch (e) {
      if (!_isLive(scope, seq) || current != filter.value) return;
      moreError.value = DataErrorMessages.fromError(e);
    } finally {
      if (_isLive(scope, seq)) loadingMore.value = false;
    }
  }

  /// "İzledim" / "Gizle" sonrası: içerik bölümlerden anında çıkar.
  /// Detay ekranındaki controller bu metodu çağırır.
  void removeFromFeed(MediaType type, int id) =>
      _hiddenKeys.add(Formatters.mediaKey(type.name, id));

  /// İşaret geri alındı: listeden çıkar ve feed'i sessizce yenile
  /// (cache görüntüsü korunur, taze veri arkada çekilir).
  void restoreToFeed(MediaType type, int id) {
    _hiddenKeys.remove(Formatters.mediaKey(type.name, id));
    loadFirstPage();
  }

  void _applyFeed(HomeFeed feed, {required bool append}) {
    if (append) {
      _feedSections.addAll(feed.sections);
    } else {
      _feedSections
        ..clear()
        ..addAll(feed.sections);
    }
    _nextOffset = feed.nextOffset;
    _hasMore = feed.hasMore;
  }

  int _bump(String scope) => _seq[scope] = (_seq[scope] ?? 0) + 1;

  bool _isLive(String scope, int seq) => _seq[scope] == seq;

  void _showStaleNotice() {
    if (_staleNoticeShown) return;
    _staleNoticeShown = true;
    Get.snackbar(
      'İçerik güncellenemedi',
      'İnternet bağlantınızı kontrol edin. Önbellekteki içerik gösteriliyor.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(12),
    );
    Future<void>.delayed(const Duration(minutes: 1), () => _staleNoticeShown = false);
  }
}