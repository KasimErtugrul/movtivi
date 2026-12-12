// lib/modules/home/home_binding.dart
import 'package:get/get.dart';

import '../../data/repositories/media_repository.dart';
import 'home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(HomeController(Get.find<MediaRepository>()));
  }
}