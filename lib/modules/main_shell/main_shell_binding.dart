// lib/modules/main_shell/main_shell_binding.dart
import 'package:get/get.dart';

import '../home/home_binding.dart';
import 'main_shell_controller.dart';

class MainShellBinding extends Bindings {
  @override
  void dependencies() {
    HomeBinding().dependencies(); // ilk sekme: Ana Sayfa
    Get.put<MainShellController>(MainShellController(), permanent: true);
  }
}