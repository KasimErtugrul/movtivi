// lib/modules/library/library_binding.dart
import 'package:get/get.dart';

import '../../data/repositories/media_repository.dart';
import '../../data/repositories/user_repository.dart';
import 'library_controller.dart';

class LibraryBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(LibraryController(
      Get.find<UserRepository>(),
      Get.find<MediaRepository>(),
    ));
  }
}