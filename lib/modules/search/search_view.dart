// lib/modules/search/search_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/status_views.dart';
import 'search_controller.dart';
import 'widgets/search_result_tile.dart';

class SearchView extends StatelessWidget {
  SearchView({super.key}) : _controller = Get.find<MovieSearchController>();

  final MovieSearchController _controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: _SearchField(controller: _controller),
      ),
      body: Obx(() {
        if (_controller.loading.value) return const _ResultsSkeleton();
        final error = _controller.loadError.value;
        if (error != null) {
          return AppErrorView(message: error, onRetry: _controller.retry);
        }
        if (!_controller.hasSearched.value) {
          return const AppEmptyView(
            title: 'Ne izlemek istersiniz?',
            subtitle:
                'Film veya dizi adını yazmaya başlayın. Arama en az 2 karakterle başlar.',
            icon: Icons.manage_search_rounded,
          );
        }
        if (_controller.results.isEmpty) {
          return AppEmptyView(
            title: 'Sonuç bulunamadı',
            subtitle:
                '"${_controller.searchedQuery.value}" ile eşleşen bir içerik yok.',
            icon: Icons.search_off_rounded,
          );
        }
        return _ResultList(controller: _controller);
      }),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final MovieSearchController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller.textController,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => controller.submitNow(),
      decoration: InputDecoration(
        hintText: 'Film veya dizi ara...',
        isDense: true,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 22,
          color: AppColors.textSecondary,
        ),
        // Sil düğmesi yalnızca metin varken görünür.
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller.textController,
          builder: (_, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Temizle',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: controller.clear,
                ),
        ),
      ),
    );
  }
}

class _ResultList extends StatelessWidget {
  const _ResultList({required this.controller});

  final MovieSearchController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final results = controller.results;
      final showFooter =
          controller.loadingMore.value || controller.moreError.value != null;
      return ListView.separated(
        controller: controller.scrollController,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        itemCount: results.length + (showFooter ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 6),
        itemBuilder: (context, index) {
          if (index >= results.length) return _SearchFooter(controller: controller);
          return SearchResultTile(media: results[index]);
        },
      );
    });
  }
}

class _SearchFooter extends StatelessWidget {
  const _SearchFooter({required this.controller});

  final MovieSearchController controller;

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

/// Arama yapılırken gösterilen iskelet.
class _ResultsSkeleton extends StatelessWidget {
  const _ResultsSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      itemCount: 7,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => const _ResultTileShimmer(),
    );
  }
}

class _ResultTileShimmer extends StatelessWidget {
  const _ResultTileShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const ShimmerBox(width: 54, height: 81, radius: 10),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 180, height: 14, radius: 7),
                SizedBox(height: 8),
                ShimmerBox(width: 110, height: 11, radius: 6),
              ],
            ),
          ),
          const ShimmerBox(width: 44, height: 22, radius: 11),
        ],
      ),
    );
  }
}