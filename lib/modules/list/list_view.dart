// lib/modules/list/list_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_navigator.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/status_views.dart';
import '../../core/widgets/tmdb_image.dart';
import '../../data/models/media_models.dart';
import '../home/widgets/rating_badge.dart';
import 'list_controller.dart';

class MediaListView extends StatelessWidget {
  MediaListView({super.key}) : _controller = Get.find<ListController>();

  final ListController _controller;

  static int _columnsFor(double width) {
    if (width < 480) return 2;
    if (width < 720) return 3;
    if (width < 1024) return 4;
    return 5;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(_controller.displayTitle)),
      ),
      body: Obx(() {
        if (_controller.firstLoadInProgress.value) {
          return PosterGridShimmer(
            columns: _columnsFor(MediaQuery.sizeOf(context).width),
          );
        }
        final error = _controller.firstLoadError.value;
        if (error != null) {
          return AppErrorView(message: error, onRetry: () => _controller.loadFirstPage());
        }
        if (_controller.listMissing.value) {
          return const AppEmptyView(
            title: 'Liste bulunamadı',
            subtitle: 'Bu liste kaldırılmış ya da şu anda kullanılamıyor olabilir.',
            icon: Icons.playlist_remove_rounded,
          );
        }
        return RefreshIndicator(
          // Yenilemede mevcut içerik ekranda kalır.
          onRefresh: () => _controller.loadFirstPage(keepContent: true),
          child: _Grid(controller: _controller),
        );
      }),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.controller});

  final ListController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = controller.items;
      final showFooter = controller.hasMore ||
          controller.loadingMore.value ||
          controller.moreError.value != null;

      return LayoutBuilder(
        builder: (context, constraints) {
          const gap = 12.0;
          final columns = MediaListView._columnsFor(constraints.maxWidth);
          final tileWidth = (constraints.maxWidth - 32 - gap * (columns - 1)) / columns;
          final tileHeight = tileWidth * 1.5 + 60;

          return CustomScrollView(
            controller: controller.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (items.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppEmptyView(
                    title: 'Bu liste boş',
                    subtitle: 'Henüz eklenmiş bir içerik yok.',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: gap,
                      childAspectRatio: tileWidth / tileHeight,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _GridTile(media: items[index]),
                      childCount: items.length,
                    ),
                  ),
                ),
              if (showFooter)
                SliverToBoxAdapter(child: _Footer(controller: controller)),
            ],
          );
        },
      );
    });
  }
}

class _GridTile extends StatelessWidget {
  const _GridTile({required this.media});

  final MediaCard media;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => AppNavigator.openDetail(media.type, media.id),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 2 / 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  TmdbImage(url: media.posterUrl),
                  if (media.voteAverage > 0)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: RatingBadge(vote: media.voteAverage),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          media.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            height: 1.25,
            color: AppColors.textPrimary,
          ),
        ),
        if (media.year != null) ...[
          const SizedBox(height: 2),
          Text(
            '${media.year}',
            style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
          ),
        ],
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.controller});

  final ListController controller;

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