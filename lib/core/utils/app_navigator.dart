// lib/core/utils/app_navigator.dart
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../data/models/media_models.dart';

/// View'lar arası tip geçişi (detay/liste) tek yerden yapılır.
abstract class AppNavigator {
  static void openDetail(MediaType type, int id) {
    Get.toNamed(AppRoutes.detail, parameters: {'type': type.name, 'id': '$id'});
  }

  static void openList(String slug, String title) {
    Get.toNamed(AppRoutes.list, parameters: {'slug': slug, 'title': title});
  }
}