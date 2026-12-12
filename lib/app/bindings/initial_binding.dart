// lib/app/bindings/initial_binding.dart  (güncellendi)
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/datasources/local/card_cache_data_source.dart';
import '../../data/datasources/local/feed_cache_data_source.dart';
import '../../data/datasources/local/prefs_cache_data_source.dart';
import '../../data/datasources/media_remote_datasource.dart';
import '../../data/datasources/supabase_guard.dart';
import '../../data/datasources/user_remote_datasource.dart';
import '../../data/repositories/media_repository.dart';
import '../../data/repositories/user_repository.dart';

/// Uygulama ömrü boyunca yaşayan bağımlılıklar.
/// Controller'lar yalnızca repository arayüzlerini görür.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final sb = Supabase.instance.client;

    // Yerel cache'ler (GetStorage, main'de init edilmiştir)
    Get.put<GetStorage>(GetStorage(), permanent: true);
    Get.lazyPut<FeedCacheDataSource>(
      () => FeedCacheDataSource(Get.find<GetStorage>()),
      fenix: true,
    );
    Get.lazyPut<CardCacheDataSource>(
      () => CardCacheDataSource(Get.find<GetStorage>()),
      fenix: true,
    );
    Get.lazyPut<PrefsCacheDataSource>(
      () => PrefsCacheDataSource(Get.find<GetStorage>()),
      fenix: true,
    );

    // Remote datasource'lar
    Get.lazyPut<SessionDataSource>(
      () => SessionDataSource(sb),
      fenix: true,
    );
    Get.lazyPut<MediaRemoteDataSource>(
      () => SupabaseMediaDataSource(sb, Get.find<SessionDataSource>()),
      fenix: true,
    );
    Get.lazyPut<UserRemoteDataSource>(
      () => SupabaseUserDataSource(sb, Get.find<SessionDataSource>()),
      fenix: true,
    );

    // Repository'ler
    Get.lazyPut<MediaRepository>(
      () => SupabaseMediaRepository(
        Get.find<MediaRemoteDataSource>(),
        Get.find<FeedCacheDataSource>(),
        Get.find<CardCacheDataSource>(),
      ),
      fenix: true,
    );
    Get.lazyPut<UserRepository>(
      () => SupabaseUserRepository(
        Get.find<UserRemoteDataSource>(),
        Get.find<CardCacheDataSource>(),
        Get.find<PrefsCacheDataSource>(),
      ),
      fenix: true,
    );
  }
}