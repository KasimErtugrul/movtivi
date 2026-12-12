// lib/modules/list/list_binding.dart
import 'package:get/get.dart';

import '../../data/repositories/media_repository.dart';
import 'list_controller.dart';

class ListBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ListController(
      Get.find<MediaRepository>(),
      slug: Get.parameters['slug'] ?? '',
      initialTitle: Get.parameters['title'] ?? 'Liste',
    ));
  }
}