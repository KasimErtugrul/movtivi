// lib/modules/onboarding/onboarding_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/status_views.dart';
import 'onboarding_controller.dart';

class OnboardingView extends StatelessWidget {
  OnboardingView({super.key}) : _controller = Get.find<OnboardingController>();

  final OnboardingController _controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hoş geldiniz'),
        actions: [
          TextButton(
            onPressed: _controller.skip,
            child: const Text('Atla'),
          ),
        ],
      ),
      body: Obx(() {
        if (_controller.loading.value) return const _GenresSkeleton();
        final error = _controller.loadError.value;
        if (error != null) {
          return AppErrorView(message: error, onRetry: _controller.loadGenres);
        }
        return SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Neleri seversiniz?',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Seçtiğiniz türler ana sayfadaki bölümleri kişiselleştirir. '
                        'Dilediğiniz zaman Ayarlar bölümünden değiştirebilirsiniz.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 20),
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
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: Obx(
                    () {
                      final saving = _controller.saving.value;
                      final count = _controller.selectedCount;
                      return FilledButton(
                        onPressed: saving ? null : _controller.saveAndContinue,
                        child: saving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(count == 0 ? 'Devam' : 'Devam ($count tür)'),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

/// Tür kartları yüklenene kadar gösterilen iskelet.
class _GenresSkeleton extends StatelessWidget {
  const _GenresSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Wrap(
        spacing: 8,
        runSpacing: 10,
        children: [
          for (var i = 0; i < 14; i++)
            ShimmerBox(width: (i % 3 + 2) * 34.0, height: 36, radius: 18),
        ],
      ),
    );
  }
}