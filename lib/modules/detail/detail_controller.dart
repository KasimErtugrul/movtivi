// lib/modules/detail/detail_controller.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/errors/data_error_messages.dart';
import '../../data/datasources/supabase_guard.dart';
import '../../data/models/detail_models.dart';
import '../../data/models/media_models.dart';
import '../../data/models/user_models.dart';
import '../../data/repositories/media_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../home/home_controller.dart';

/// Detay ekranı controller'ı. "Detaydan detaya" gezinilebileceği için
/// binding'de "type:id" tag'i ile kaydedilir (bkz. [tagFor]).
class DetailController extends GetxController {
  DetailController(this._mediaRepo, this._userRepo, this._type, this._id);

  final MediaRepository _mediaRepo;
  final UserRepository _userRepo;
  final MediaType _type;
  final int _id;

  /// Controller tag'i: "movie:603" biçiminde.
  static String tagFor(MediaType type, int id) => '${type.name}:$id';

  /// Rota parametrelerini (AppNavigator.openDetail) çözer.
  static (MediaType, int) argsFromParameters(Map<String, String> parameters) {
    final type = MediaType.parse(parameters['type']);
    final id = int.tryParse(parameters['id'] ?? '') ?? 0;
    return (type, id);
  }

  String get tag => tagFor(_type, _id);

  // Durum
  final loading = false.obs;
  final loadError = Rxn<String>();

  /// notFound: içerik veritabanında yok.
  final notFound = false.obs;
  final detail = Rxn<MediaDetail>();

  /// Bu içerikteki işaretler (favorite/watched/watchlist/hidden).
  final statuses = <UserMediaStatus>[].obs;

  /// Sunucu yazımı süren işaretler (düğme kilitlenmesi).
  final markBusy = <UserMediaStatus>[].obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    if (loading.value) return;
    loading.value = true;
    loadError.value = null;
    notFound.value = false;
    try {
      final d = await _mediaRepo.getDetail(_type, _id);
      detail.value = d;
      unawaited(_loadStatuses());
    } on DataException catch (e) {
      if (e.type == DataErrorType.notFound) {
        notFound.value = true;
      } else {
        loadError.value = DataErrorMessages.fromError(e);
      }
    } finally {
      loading.value = false;
    }
  }

  Future<void> _loadStatuses() async {
    try {
      final s = await _userRepo.getStatuses(_type, _id);
      statuses
        ..clear()
        ..addAll(s);
    } on DataException {
      // İşaret durumu kritik değil; detay yine de gösterilir.
    }
  }

  bool has(UserMediaStatus status) => statuses.contains(status);

  /// Optimistic işaretleme: UI anında güncellenir, sunucu yazımı arkada
  /// yapılır. Hata olursa durum geri alınır; başarıda "Geri al" snackbar'ı
  /// gösterilir. [showSnackbar] false ise (Geri al aksiyonundan gelen
  /// çağrılar) sonuç snackbar'ı bastırılır, hata yine gösterilir.
  Future<void> toggleStatus(
    UserMediaStatus status, {
    bool showSnackbar = true,
  }) async {
    if (markBusy.contains(status)) return;
    final enabled = !statuses.contains(status);

    // 1) Optimistic güncelleme + feed etkisi
    if (enabled) {
      statuses.add(status);
    } else {
      statuses.remove(status);
    }
    _syncFeedRemoval(status, enabled);

    // 2) Sunucuya yazım
    markBusy.add(status);
    try {
      final d = detail.value;
      if (d != null) _userRepo.saveCard(_cardFrom(d));
      await _userRepo.setStatus(_type, _id, status, enabled);
      if (showSnackbar) {
        _showResultSnackbar(status, enabled);
      }
    } on DataException catch (e) {
      // 3) Hata: geri al
      if (enabled) {
        statuses.remove(status);
      } else {
        statuses.add(status);
      }
      _syncFeedRemoval(status, !enabled);
      Get.snackbar(
        'İşlem başarısız',
        DataErrorMessages.fromError(e),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(12),
      );
    } finally {
      markBusy.remove(status);
    }
  }

  /// İzledim / Gizle işaretleri içeriği ana sayfa bölümlerinden çıkarır;
  /// geri alınıca feed sessizce yenilenir.
  void _syncFeedRemoval(UserMediaStatus status, bool enabled) {
    if (status != UserMediaStatus.watched && status != UserMediaStatus.hidden) {
      return;
    }
    if (!Get.isRegistered<HomeController>()) return;
    final home = Get.find<HomeController>();
    if (enabled) {
      home.removeFromFeed(_type, _id);
    } else {
      home.restoreToFeed(_type, _id);
    }
  }

  void _showResultSnackbar(UserMediaStatus status, bool enabled) {
    final title = switch (status) {
      UserMediaStatus.watchlist =>
        enabled ? 'İzleme listesine eklendi' : 'İzleme listesinden çıkarıldı',
      UserMediaStatus.watched =>
        enabled ? 'İzledim olarak işaretlendi' : 'İzledim işareti kaldırıldı',
      UserMediaStatus.favorite =>
        enabled ? 'Favorilere eklendi' : 'Favorilerden çıkarıldı',
      UserMediaStatus.hidden => enabled ? 'Gizlendi' : 'Gizleme kaldırıldı',
    };
    Get.snackbar(
      title,
      'Bu işlemi geri alabilirsiniz.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 4),
      margin: const EdgeInsets.all(12),
      mainButton: TextButton(
        // Geri al: aynı toggle yeniden çağrılır; sonuç snackbar'ı bastırılır.
        onPressed: () => toggleStatus(status, showSnackbar: false),
        child: const Text('Geri al'),
      ),
    );
  }

  /// URL kaynağını güvenli biçimde Uri'ye çevirir. Model getter'ları
  /// Uri? (örn. trailerUrl) veya String? (örn. watch.link) döndürebildiği
  /// için iki tipi de kabul eder; bozuk/boş değerde null döner.
  /// URL kaynağını güvenli biçimde Uri'ye çevirir. Model getter'ları
  /// Uri? (örn. trailerUrl) veya String? (örn. watch.link) döndürebildiği
  /// için iki tipi de kabul eder; bozuk/boş değerde null döner.
  Uri? _uriFrom(Object? raw) {
    if (raw == null) return null;
    if (raw is Uri) return raw;
    if (raw is String) {
      if (raw.isEmpty) return null;
      return Uri.tryParse(raw);
    }
    return null;
  }

  Future<void> openTrailer() async {
    final uri = _uriFrom(detail.value?.trailerUrl);
    if (uri == null) return;
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showLaunchFail();
      }
    } on Exception {
      _showLaunchFail();
    }
  }

  Future<void> openWatchLink() async {
    final uri = _uriFrom(detail.value?.watch.link);
    if (uri == null) return;
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showLaunchFail();
      }
    } on Exception {
      _showLaunchFail();
    }
  }

  void _showLaunchFail() {
    Get.snackbar(
      'Bağlantı açılamadı',
      'Cihazınızda bu bağlantıyı açabilecek bir uygulama bulunamadı.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(12),
    );
  }

  /// İşaretleme anında kitaplıkta gösterilecek kart bilgisi saklanır.
  static MediaCard _cardFrom(MediaDetail d) => MediaCard(
    id: d.id,
    type: d.type,
    title: d.title,
    posterPath: d.posterPath,
    backdropPath: d.backdropPath,
    voteAverage: d.voteAverage,
    year: d.releaseDate?.year,
  );
}
