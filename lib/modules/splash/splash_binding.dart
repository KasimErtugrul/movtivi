// lib/modules/splash/splash_binding.dart
import 'package:get/get.dart';

import '../../data/datasources/local/prefs_cache_data_source.dart';
import '../../data/datasources/supabase_guard.dart';
import 'splash_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SplashController(
      Get.find<SessionDataSource>(),
      Get.find<PrefsCacheDataSource>(),
    ));
  }
}