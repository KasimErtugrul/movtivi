// lib/modules/home/home_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/status_views.dart';
import '../../data/models/media_models.dart';
import 'home_controller.dart';
import 'widgets/backdrop_row_section.dart';
import 'widgets/compact_row_section.dart';
import 'widgets/hero_carousel.dart';
import 'widgets/home_skeleton.dart';
import 'widgets/poster_row_section.dart';
import 'widgets/top10_section.dart';

class HomeView extends StatelessWidget {
  HomeView({super.key}) : _controller = Get.find<HomeController>();

  final HomeController _controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MovTivi')),
      body: Obx(
        () {
          if (_controller.firstLoadInProgress.value) return const HomeSkeleton();
          final error = _controller.firstLoadError.value;
          if (error != null) {
            return AppErrorView(message: error, onRetry: _controller.loadFirstPage);
          }
          return RefreshIndicator(
            onRefresh: _controller.loadFirstPage,
            child: _FeedList(controller: _controller),
          );
        },
      ),
    );
  }
}

class _FeedList extends StatelessWidget {
  const _FeedList({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final sections = controller.sections;
      final showFooter = controller.hasMore ||
          controller.loadingMore.value ||
          controller.moreError.value != null;
      final itemCount = sections.isEmpty ? 1 : 1 + sections.length + (showFooter ? 1 : 0);

      return ListView.builder(
        controller: controller.scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          if (sections.isEmpty) {
            return AppEmptyView(
              title: 'Gösterilecek içerik yok',
              subtitle: 'Filtreyi değiştirmeyi ya da aşağı çekerek yenilemeyi deneyin.',
            );
          }
          if (index == 0) return const _FilterHeader();
          final sectionIndex = index - 1;
          if (sectionIndex < sections.length) {
            return _sectionFor(sections[sectionIndex]);
          }
          return _FeedFooter(controller: controller);
        },
      );
    });
  }

  Widget _sectionFor(HomeSection section) {
    return switch (section.layout) {
      SectionLayout.hero => HeroCarousel(items: section.items),
      SectionLayout.top10 => Top10Section(section: section),
      SectionLayout.backdropRow => BackdropRowSection(section: section),
      SectionLayout.compact => CompactRowSection(section: section),
      SectionLayout.posterRow => PosterRowSection(section: section),
    };
  }
}

class _FilterHeader extends StatelessWidget {
  const _FilterHeader();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Obx(
        () => SegmentedButton<MediaFilter>(
          segments: const [
            ButtonSegment(value: MediaFilter.all, label: Text('Tümü')),
            ButtonSegment(value: MediaFilter.movie, label: Text('Film')),
            ButtonSegment(value: MediaFilter.tv, label: Text('Dizi')),
          ],
          selected: {controller.filter.value},
          onSelectionChanged: (selection) => controller.setFilter(selection.first),
          showSelectedIcon: false,
        ),
      ),
    );
  }
}

class _FeedFooter extends StatelessWidget {
  const _FeedFooter({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.loadingMore.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            ),
          ),
        );
      }
      final error = controller.moreError.value;
      if (error != null) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
          child: Column(
            children: [
              Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: controller.loadMore,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Tekrar dene'),
              ),
            ],
          ),
        );
      }
      return const SizedBox(height: 8);
    });
  }
}