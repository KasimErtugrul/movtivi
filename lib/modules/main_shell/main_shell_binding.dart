// lib/modules/main_shell/main_shell_binding.dart  (5. aşamada güncellendi)
import 'package:get/get.dart';

import '../home/home_binding.dart';
import '../library/library_binding.dart';
import '../search/search_binding.dart';
import '../settings/settings_binding.dart';
import 'main_shell_controller.dart';

class MainShellBinding extends Bindings {
  @override
  void dependencies() {
    // Kitaplık, sekme değişimini dinlediği için shell controller ÖNCE
    // kaydedilir; ardından tab modülleri.
    Get.put<MainShellController>(MainShellController(), permanent: true);
    HomeBinding().dependencies(); // sekme 0: Ana Sayfa
    SearchBinding().dependencies(); // sekme 1: Ara
    LibraryBinding().dependencies(); // sekme 2: Kitaplığım
    SettingsBinding().dependencies(); // sekme 3: Ayarlar
  }
}