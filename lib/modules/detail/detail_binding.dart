// lib/modules/detail/detail_binding.dart
import 'package:get/get.dart';

import '../../data/repositories/media_repository.dart';
import '../../data/repositories/user_repository.dart';
import 'detail_controller.dart';

class DetailBinding extends Bindings {
  @override
  void dependencies() {
    // Aynı anda birden fazla detay açık olabileceği için controller
    // "type:id" tag'i ile saklanır.
    final (type, id) = DetailController.argsFromParameters(Map<String, String>.from(Get.parameters));
    Get.put(
      DetailController(
        Get.find<MediaRepository>(),
        Get.find<UserRepository>(),
        type,
        id,
      ),
      tag: DetailController.tagFor(type, id),
    );
  }
}
