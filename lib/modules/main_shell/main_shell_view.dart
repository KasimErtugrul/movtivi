// lib/modules/main_shell/main_shell_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/widgets/status_views.dart';
import '../home/home_view.dart';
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
            const _PendingTab(
              icon: Icons.search_rounded,
              title: 'Ara',
              message: 'Arama bölümü hazırlanıyor.',
            ),
            const _PendingTab(
              icon: Icons.video_library_rounded,
              title: 'Kitaplığım',
              message: 'Kitaplığınız hazırlanıyor.',
            ),
            const _PendingTab(
              icon: Icons.settings_rounded,
              title: 'Ayarlar',
              message: 'Ayarlar hazırlanıyor.',
            ),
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

/// Geçici sekme içeriği: 5. aşamada Ara / Kitaplığım / Ayarlar modülleri ile
/// değiştirilecek (MainShellBinding de o aşamada güncellenecek).
class _PendingTab extends StatelessWidget {
  const _PendingTab({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: AppEmptyView(icon: icon, title: message),
    );
  }
}