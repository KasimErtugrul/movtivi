// lib/modules/splash/splash_controller.dart
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../data/datasources/local/prefs_cache_data_source.dart';
import '../../data/datasources/supabase_guard.dart';

class SplashController extends GetxController {
  SplashController(this._session, this._prefsCache);

  final SessionDataSource _session;
  final PrefsCacheDataSource _prefsCache;

  @override
  void onInit() {
    super.onInit();
    _start();
  }

  Future<void> _start() async {
    // Oturum denemesi + minimum bekleme. Oturum açılamasa bile akış devam
    // eder: feed ve liste çağrıları oturumsuz da çalışır.
    await Future.wait<void>([
      _session.trySession(),
      Future<void>.delayed(const Duration(milliseconds: 800)),
    ]);
    Get.offNamed(_prefsCache.onboardingSeen ? AppRoutes.main : AppRoutes.onboarding);
  }
}