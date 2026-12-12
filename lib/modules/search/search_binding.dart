// lib/modules/search/search_binding.dart
import 'package:get/get.dart';

import '../../data/repositories/media_repository.dart';
import 'search_controller.dart';

class SearchBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(MovieSearchController(Get.find<MediaRepository>()));
  }
}