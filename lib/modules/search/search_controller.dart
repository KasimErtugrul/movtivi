// lib/modules/search/search_controller.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/errors/data_error_messages.dart';
import '../../core/utils/formatters.dart';
import '../../data/datasources/supabase_guard.dart';
import '../../data/models/media_models.dart';
import '../../data/repositories/media_repository.dart';

/// Arama ekranı controller'ı.
/// - 400 ms debounce, en az 2 karakter.
/// - Sayfalama `SearchPage.hasMore` ile (proxy en fazla 10 sayfa döner).
/// - Geç gelen eski cevaplar `_runSeq` / `_moreSeq` sayaçlarıyla yok sayılır.
///
/// Not: Sınıf adı bilinçli olarak `SearchController` DEĞİLDİR; Flutter'ın
/// `material` kütüphanesindeki `SearchController` sınıfıyla çakışmasın diye
/// `MovieSearchController` olarak adlandırılmıştır.
class MovieSearchController extends GetxController {
  MovieSearchController(this._repo);

  final MediaRepository _repo;

  // Durum
  final loading = false.obs;
  final loadError = Rxn<String>();
  final results = <MediaCard>[].obs;
  final hasSearched = false.obs;

  /// Son aranan sorgu (boş sonuç metninde gösterilir).
  final searchedQuery = ''.obs;
  final loadingMore = false.obs;
  final moreError = Rxn<String>();

  final textController = TextEditingController();
  final scrollController = ScrollController();

  Timer? _debounceTimer;
  String _lastQuery = '';
  int _nextPage = 1;
  bool _hasMore = false;
  int _runSeq = 0;
  int _moreSeq = 0;

  static const _debounceDuration = Duration(milliseconds: 400);
  static const _minQueryLength = 2;
  static const _loadMoreThreshold = 600.0;

  @override
  void onInit() {
    super.onInit();
    textController.addListener(_onTextChanged);
    scrollController.addListener(_onScroll);
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    textController
      ..removeListener(_onTextChanged)
      ..dispose();
    scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.onClose();
  }

  void _onTextChanged() {
    final query = textController.text.trim();
    if (query.length < _minQueryLength) {
      // Sorgu kısaldı: bekleyen isteği iptal et, sonucu temizle.
      _debounceTimer?.cancel();
      _runSeq++;
      _reset();
      return;
    }
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDuration, () => _onQuerySettled(query));
  }

  /// Klavyedeki "ara" düğmesi: debounce beklemeden arar.
  void submitNow() {
    final query = textController.text.trim();
    if (query.length < _minQueryLength) return;
    _debounceTimer?.cancel();
    _runSearch(query);
  }

  /// Hata ekranındaki "Tekrar dene".
  void retry() {
    final query = textController.text.trim();
    if (query.length < _minQueryLength) return;
    _runSearch(query);
  }

  /// Metindeki sil düğmesi ve boşaltma.
  void clear() {
    _debounceTimer?.cancel();
    _runSeq++;
    textController.clear();
    _reset();
  }

  void _onQuerySettled(String query) {
    // Aynı sorgu submitNow ile zaten çalıştıysa (ve hata yoksa) yeniden arama.
    if (query == _lastQuery && !loading.value && loadError.value == null) return;
    _runSearch(query);
  }

  Future<void> _runSearch(String query) async {
    final seq = ++_runSeq;
    _lastQuery = query;
    loading.value = true;
    loadError.value = null;
    moreError.value = null;
    loadingMore.value = false;
    results.clear();
    searchedQuery.value = query;
    hasSearched.value = true;
    _nextPage = 1;
    _hasMore = false;

    try {
      final page = await _repo.search(query);
      if (seq != _runSeq) return; // geç gelen eski cevap: yok say
      results.addAll(page.results);
      _nextPage = page.page + 1;
      _hasMore = page.hasMore;
    } on DataException catch (e) {
      if (seq != _runSeq) return;
      loadError.value = DataErrorMessages.fromError(e);
    } finally {
      if (seq == _runSeq) loading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (!_hasMore || loading.value || loadingMore.value) return;
    final query = _lastQuery;
    final seq = ++_moreSeq;
    moreError.value = null;
    loadingMore.value = true;
    try {
      final page = await _repo.search(query, page: _nextPage);
      if (seq != _moreSeq) return;
      // Sayfalar arası tekrar eden sonuçları ele.
      final known = results
          .map((m) => Formatters.mediaKey(m.type.name, m.id))
          .toSet();
      for (final m in page.results) {
        if (known.add(Formatters.mediaKey(m.type.name, m.id))) results.add(m);
      }
      _nextPage = page.page + 1;
      _hasMore = page.hasMore;
    } on DataException catch (e) {
      if (seq != _moreSeq) return;
      moreError.value = DataErrorMessages.fromError(e);
    } finally {
      if (seq == _moreSeq) loadingMore.value = false;
    }
  }

  void _onScroll() {
    if (moreError.value != null) return; // hata durumunda manuel "Tekrar dene"
    if (scrollController.hasClients &&
        scrollController.position.extentAfter < _loadMoreThreshold) {
      loadMore();
    }
  }

  void _reset() {
    _lastQuery = '';
    loading.value = false;
    loadError.value = null;
    loadingMore.value = false;
    moreError.value = null;
    hasSearched.value = false;
    searchedQuery.value = '';
    results.clear();
    _nextPage = 1;
    _hasMore = false;
    if (scrollController.hasClients) scrollController.jumpTo(0);
  }
}