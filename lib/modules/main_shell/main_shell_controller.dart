// lib/modules/main_shell/main_shell_controller.dart
import 'package:get/get.dart';

/// Alt menü sekme indeksi. IndexedStack sayesinde sekme durumu korunur.
class MainShellController extends GetxController {
  final index = 0.obs;

  void setTab(int value) => index.value = value;
}