// lib/modules/main_shell/main_shell_view.dart  (5. aşamada güncellendi)
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../home/home_view.dart';
import '../library/library_view.dart';
import '../search/search_view.dart';
import '../settings/settings_view.dart';
import 'main_shell_controller.dart';

class MainShellView extends StatelessWidget {
  MainShellView({super.key}) : _controller = Get.find<MainShellController>();

  final MainShellController _controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack: sekme değişse de diğer sekmeler alive kalır (durum korunur).
      body: Obx(
        () => IndexedStack(
          index: _controller.index.value,
          children: [
            HomeView(),
            SearchView(),
            LibraryView(),
            SettingsView(),
          ],
        ),
      ),
      bottomNavigationBar: Obx(
        () => NavigationBar(
          selectedIndex: _controller.index.value,
          onDestinationSelected: _controller.setTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Ana Sayfa',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_outlined),
              selectedIcon: Icon(Icons.search_rounded),
              label: 'Ara',
            ),
            NavigationDestination(
              icon: Icon(Icons.video_library_outlined),
              selectedIcon: Icon(Icons.video_library_rounded),
              label: 'Kitaplığım',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'Ayarlar',
            ),
          ],
        ),
      ),
    );
  }
}