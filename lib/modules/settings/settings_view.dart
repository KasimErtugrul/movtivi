// lib/modules/settings/settings_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/status_views.dart';
import 'settings_controller.dart';

/// TMDB marka mavisi (yalnızca buradaki logo yedeği için kullanılır).
const _tmdbBlue = Color(0xFF01B4E4);

class SettingsView extends StatelessWidget {
  SettingsView({super.key}) : _controller = Get.find<SettingsController>();

  final SettingsController _controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: Obx(() {
        if (_controller.loading.value) return const _SettingsSkeleton();
        final error = _controller.loadError.value;
        if (error != null) {
          return AppErrorView(message: error, onRetry: _controller.load);
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            const _SectionTitle('Favori türler'),
            const SizedBox(height: 4),
            Text(
              'Seçtiğiniz türler ana sayfadaki bölüm sırasını kişiselleştirir. '
              'Aynı ada sahip film ve dizi türleri birlikte seçilir.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            Obx(
              () => Wrap(
                spacing: 8,
                runSpacing: 10,
                children: [
                  for (final group in _controller.genres)
                    FilterChip(
                      label: Text(group.name),
                      selected: _controller.selectedNames.contains(group.name),
                      onSelected: (_) => _controller.toggle(group.name),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Obx(() {
              final saving = _controller.saving.value;
              final count = _controller.selectedCount;
              return FilledButton(
                onPressed: saving ? null : _controller.save,
                child: saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(count == 0
                        ? 'Favorileri kaydet'
                        : 'Favorileri kaydet ($count tür)'),
              );
            }),
            const SizedBox(height: 28),
            const _SectionTitle('Yasal bilgiler'),
            const SizedBox(height: 10),
            const _LegalCard(),
          ],
        );
      }),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    );
  }
}

/// TMDB atıf kartı. Logo, proje kökünde `assets/tmdb_logo.png` yolunda
/// bulunmalıdır (pubspec'a ekleniş şekli README'de anlatılmıştır). Dosya
/// yoksa uygulama çökmez, yedek bir rozet gösterilir.
class _LegalCard extends StatelessWidget {
  const _LegalCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.asset(
              'assets/tmdb_logo.png',
              height: 30,
              fit: BoxFit.contain,
              // Logo dosyası eklenmemişse yedek rozet.
              errorBuilder: (_, _, _) => Container(
                height: 30,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: _tmdbBlue,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'TMDB',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Bu ürün TMDB API\'sini kullanır ancak TMDB tarafından '
            'onaylanmamış veya sertifikalandırılmamıştır.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(color: AppColors.outline, height: 1),
          const SizedBox(height: 14),
          const Text(
            'İzleme platformu bilgileri JustWatch tarafından sağlanmaktadır. '
            'Kaynak: JustWatch',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Ayarlar yüklenirken gösterilen iskelet.
class _SettingsSkeleton extends StatelessWidget {
  const _SettingsSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const ShimmerBox(width: 120, height: 18, radius: 9),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: [
            for (var i = 0; i < 14; i++)
              ShimmerBox(width: (i % 3 + 2) * 34.0, height: 36, radius: 18),
          ],
        ),
        const SizedBox(height: 18),
        const ShimmerBox(width: double.infinity, height: 44, radius: 22),
        const SizedBox(height: 28),
        const ShimmerBox(width: 140, height: 18, radius: 9),
        const SizedBox(height: 10),
        const ShimmerBox(width: double.infinity, height: 140, radius: 14),
      ],
    );
  }
}