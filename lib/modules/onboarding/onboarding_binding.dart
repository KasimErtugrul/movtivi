// lib/modules/onboarding/onboarding_binding.dart
import 'package:get/get.dart';

import '../../data/datasources/local/prefs_cache_data_source.dart';
import '../../data/repositories/media_repository.dart';
import '../../data/repositories/user_repository.dart';
import 'onboarding_controller.dart';

class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(OnboardingController(
      Get.find<MediaRepository>(),
      Get.find<UserRepository>(),
      Get.find<PrefsCacheDataSource>(),
    ));
  }
}