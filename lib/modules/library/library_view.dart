// lib/modules/library/library_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/status_views.dart';
import '../../data/models/user_models.dart';
import '../home/widgets/media_poster_card.dart';
import 'library_controller.dart';

/// Boş sekme metinleri (hem _LibraryTab hem _LibraryGrid kullanır).
String libraryEmptyTitle(UserMediaStatus status) => switch (status) {
      UserMediaStatus.watchlist => 'İzleme listeniz boş',
      UserMediaStatus.watched => 'Henüz bir şey işaretlemediniz',
      UserMediaStatus.favorite => 'Favorileriniz boş',
      UserMediaStatus.hidden => 'Gizlenen içerik yok',
    };

String libraryEmptySubtitle(UserMediaStatus status) => switch (status) {
      UserMediaStatus.watchlist =>
        'Detay ekranındaki "İzleyeceklerim" düğmesiyle içerik ekleyin.',
      UserMediaStatus.watched =>
        'Detay ekranında "İzledim" olarak işaretlediğiniz içerikler burada listelenir.',
      UserMediaStatus.favorite =>
        'Detay ekranındaki kalp düğmesiyle favorilerinize ekleyin.',
      UserMediaStatus.hidden =>
        'Ana sayfada görmek istemediğiniz içerikleri detay ekranından gizleyebilirsiniz.',
    };

IconData libraryEmptyIcon(UserMediaStatus status) => switch (status) {
      UserMediaStatus.watchlist => Icons.bookmark_border_rounded,
      UserMediaStatus.watched => Icons.check_circle_outline_rounded,
      UserMediaStatus.favorite => Icons.favorite_border_rounded,
      UserMediaStatus.hidden => Icons.visibility_off_outlined,
    };

class LibraryView extends StatefulWidget {
  const LibraryView({super.key});

  @override
  State<LibraryView> createState() => _LibraryViewState();
}

class _LibraryViewState extends State<LibraryView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final LibraryController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<LibraryController>();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return; // animasyon bitince tetiklenir
    _controller.setTab(_tabController.index);
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitaplığım'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'İzleyeceklerim'),
            Tab(text: 'İzlediklerim'),
            Tab(text: 'Favoriler'),
            Tab(text: 'Gizlenenler'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          for (final status in LibraryController.tabStatuses)
            _LibraryTab(status: status),
        ],
      ),
    );
  }
}

class _LibraryTab extends StatelessWidget {
  const _LibraryTab({required this.status});

  final UserMediaStatus status;

  static int _columnsFor(double width) {
    if (width < 480) return 2;
    if (width < 720) return 3;
    if (width < 1024) return 4;
    return 5;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LibraryController>();
    return Obx(() {
      if (controller.firstLoadInProgress[status]!.value) {
        return PosterGridShimmer(
          columns: _columnsFor(MediaQuery.sizeOf(context).width),
        );
      }
      final error = controller.firstLoadError[status]!.value;
      if (error != null) {
        return AppErrorView(
          message: error,
          onRetry: () => controller.loadFirstPage(status),
        );
      }
      return RefreshIndicator(
        // Yenilemede mevcut içerik ekranda kalır.
        onRefresh: () => controller.loadFirstPage(status, silent: true),
        child: _LibraryGrid(controller: controller, status: status),
      );
    });
  }
}

class _LibraryGrid extends StatelessWidget {
  const _LibraryGrid({required this.controller, required this.status});

  final LibraryController controller;
  final UserMediaStatus status;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = controller.cards[status]!;
      final showFooter = controller.loadingMore[status]!.value ||
          controller.moreError[status]!.value != null;

      return LayoutBuilder(
        builder: (context, constraints) {
          const gap = 12.0;
          final columns = _LibraryTab._columnsFor(constraints.maxWidth);
          final tileWidth =
              (constraints.maxWidth - 32 - gap * (columns - 1)) / columns;
          final tileHeight = tileWidth * 1.5 + 60;

          return CustomScrollView(
            controller: controller.scrollControllers[status],
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppEmptyView(
                    title: libraryEmptyTitle(status),
                    subtitle: libraryEmptySubtitle(status),
                    icon: libraryEmptyIcon(status),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: gap,
                      childAspectRatio: tileWidth / tileHeight,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => MediaPosterCard(
                        media: items[index],
                        width: tileWidth,
                      ),
                      childCount: items.length,
                    ),
                  ),
                ),
              if (showFooter)
                SliverToBoxAdapter(child: _LibraryFooter(controller: controller, status: status)),
            ],
          );
        },
      );
    });
  }
}

class _LibraryFooter extends StatelessWidget {
  const _LibraryFooter({required this.controller, required this.status});

  final LibraryController controller;
  final UserMediaStatus status;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.loadingMore[status]!.value) {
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
      final error = controller.moreError[status]!.value;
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
                onPressed: () => controller.loadMore(status),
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