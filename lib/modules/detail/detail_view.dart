// lib/modules/detail/detail_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/status_views.dart';
import '../../core/widgets/tmdb_image.dart';
import '../../data/models/detail_models.dart';
import '../../data/models/media_models.dart';
import '../../data/models/user_models.dart';
import 'detail_controller.dart';

class DetailView extends StatelessWidget {
  DetailView({super.key})
      : _controller = Get.find<DetailController>(tag: _tagFromParameters());

  final DetailController _controller;

  static String _tagFromParameters() {
    final (type, id) = DetailController.argsFromParameters(Map<String, String>.from(Get.parameters));
    return DetailController.tagFor(type, id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (_controller.loading.value) return const _DetailSkeleton();
        if (_controller.notFound.value) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detay')),
            body: const AppEmptyView(
              title: 'İçerik bulunamadı',
              subtitle: 'Bu içerik kaldırılmış ya da erişilemiyor olabilir.',
              icon: Icons.movie_creation_outlined,
            ),
          );
        }
        final error = _controller.loadError.value;
        if (error != null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detay')),
            body: AppErrorView(message: error, onRetry: _controller.load),
          );
        }
        final detail = _controller.detail.value;
        if (detail == null) return const _DetailSkeleton();
        return _DetailContent(controller: _controller, detail: detail);
      }),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.controller, required this.detail});

  final DetailController controller;
  final MediaDetail detail;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 230,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                TmdbImage(url: detail.backdropUrl, icon: Icons.theaters_rounded),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.center,
                      colors: [Color(0xCC0B0E13), Colors.transparent],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Header(detail: detail),
              _ActionBar(controller: controller),
              _Overview(detail: detail),
              _Genres(genres: detail.genres),
              _MetaRows(detail: detail),
              if (detail.cast.isNotEmpty) _CastSection(cast: detail.cast),
              if (detail.trailerYoutubeKey != null)
                _TrailerSection(controller: controller),
              if (detail.watch.flatrate.isNotEmpty ||
                  detail.watch.free.isNotEmpty ||
                  detail.watch.ads.isNotEmpty ||
                  detail.watch.rent.isNotEmpty ||
                  detail.watch.buy.isNotEmpty)
                _WatchSection(controller: controller, watch: detail.watch),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.detail});

  final MediaDetail detail;

  @override
  Widget build(BuildContext context) {
    final metaLine = [
      Formatters.yearText(detail.releaseDate),
      detail.type == MediaType.movie
          ? Formatters.runtimeText(detail.runtime)
          : Formatters.seasonEpisodeText(detail.seasons, detail.episodes),
    ].whereType<String>().join(' · ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 110,
              height: 165,
              child: TmdbImage(url: detail.posterUrl),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (detail.originalTitle != null && detail.originalTitle != detail.title) ...[
                  const SizedBox(height: 4),
                  Text(
                    detail.originalTitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (metaLine.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    metaLine,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 18, color: AppColors.accent),
                    const SizedBox(width: 4),
                    Text(
                      Formatters.voteText(detail.voteAverage),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (detail.voteCount > 0) ...[
                      const SizedBox(width: 6),
                      Text(
                        '(${detail.voteCount} oy)',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dört işaret düğmesi: İzleme Listesi, İzledim, Favori, Gizle.
/// Optimistic çalışır: dokunuş anında durum değişir, hata olursa geri alınır.
class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.controller});

  final DetailController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Obx(
        () => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final status in UserMediaStatus.values)
              _ActionButton(
                status: status,
                selected: controller.statuses.contains(status),
                busy: controller.markBusy.contains(status),
                onTap: () => controller.toggleStatus(status),
              ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.status,
    required this.selected,
    required this.busy,
    required this.onTap,
  });

  final UserMediaStatus status;
  final bool selected;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (label, icon, selectedIcon) = switch (status) {
      UserMediaStatus.watchlist => (
          'İzleme Listesi',
          Icons.bookmark_add_outlined,
          Icons.bookmark_rounded,
        ),
      UserMediaStatus.watched => (
          'İzledim',
          Icons.check_circle_outline_rounded,
          Icons.check_circle_rounded,
        ),
      UserMediaStatus.favorite => (
          'Favori',
          Icons.favorite_outline_rounded,
          Icons.favorite_rounded,
        ),
      UserMediaStatus.hidden => (
          'Gizle',
          Icons.visibility_off_outlined,
          Icons.visibility_off_rounded,
        ),
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentMuted : AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: selected ? AppColors.accent : AppColors.outline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (busy)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(
                selected ? selectedIcon : icon,
                size: 16,
                color: selected ? AppColors.accent : AppColors.textSecondary,
              ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.accent : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.detail});

  final MediaDetail detail;

  @override
  Widget build(BuildContext context) {
    final overview = detail.overview;
    if (overview == null || overview.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (detail.tagline != null && detail.tagline!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                detail.tagline!,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontStyle: FontStyle.italic,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          const Text(
            'Konu',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            overview,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textPrimary,
            ),
          ),
          if (detail.overviewIsFallback) ...[
            const SizedBox(height: 6),
            const Text(
              'Bu içeriğin Türkçe özeti yok; özet İngilizce gösteriliyor.',
              style: TextStyle(fontSize: 11.5, color: AppColors.textFaint),
            ),
          ],
        ],
      ),
    );
  }
}

class _Genres extends StatelessWidget {
  const _Genres({required this.genres});

  final List<({int id, String name})> genres;

  @override
  Widget build(BuildContext context) {
    if (genres.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final genre in genres)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.outline),
              ),
              child: Text(
                genre.name,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MetaRows extends StatelessWidget {
  const _MetaRows({required this.detail});

  final MediaDetail detail;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[
      if (detail.status != null && detail.status!.isNotEmpty) ('Durum', detail.status!),
      if (detail.type == MediaType.movie)
        if (Formatters.runtimeText(detail.runtime) != null)
          ('Süre', Formatters.runtimeText(detail.runtime)!),
      if (detail.type == MediaType.tv)
        if (Formatters.seasonEpisodeText(detail.seasons, detail.episodes) != null)
          ('Yapı', Formatters.seasonEpisodeText(detail.seasons, detail.episodes)!),
      if (detail.certification != null && detail.certification!.isNotEmpty)
        ('Derecelendirme', detail.certification!),
      if (detail.directors.isNotEmpty)
        (detail.type == MediaType.movie ? 'Yönetmen' : 'Yaratıcı',
            detail.directors.join(', ')),
    ];

    if (rows.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CastSection extends StatelessWidget {
  const _CastSection({required this.cast});

  final List<CastMember> cast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Oyuncular',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 132,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: cast.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final member = cast[index];
                return SizedBox(
                  width: 76,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 70,
                          height: 70,
                          child: TmdbImage(url: member.photoUrl, icon: Icons.person_rounded),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        member.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (member.character != null && member.character!.isNotEmpty)
                        Text(
                          member.character!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppColors.textFaint,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TrailerSection extends StatelessWidget {
  const _TrailerSection({required this.controller});

  final DetailController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: OutlinedButton.icon(
        onPressed: controller.openTrailer,
        icon: const Icon(Icons.play_circle_outline_rounded, size: 20),
        label: const Text('Fragmanı Aç'),
      ),
    );
  }
}

class _WatchSection extends StatelessWidget {
  const _WatchSection({required this.controller, required this.watch});

  final DetailController controller;
  final WatchInfo watch;

  @override
  Widget build(BuildContext context) {
    final groups = <(String, List<WatchProvider>)>[
      ('Abonelik', watch.flatrate),
      ('Ücretsiz', watch.free),
      ('Reklamlı', watch.ads),
      ('Kirala', watch.rent),
      ('Satın Al', watch.buy),
    ].where((g) => g.$2.isNotEmpty).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nerede İzlenir',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          for (final (label, providers) in groups) ...[
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final provider in providers)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 44,
                      height: 44,
                      color: AppColors.surfaceHigh,
                      child: TmdbImage(
                        url: provider.logoUrl,
                        icon: Icons.tv_rounded,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'Platform bilgisi ${watch.attribution} tarafından sağlanır.',
            style: const TextStyle(fontSize: 11.5, color: AppColors.textFaint),
          ),
          if (watch.link != null)
            TextButton(
              onPressed: controller.openWatchLink,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.accent,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              child: const Text('Platform sayfasını aç'),
            ),
        ],
      ),
    );
  }
}

/// Detay ilk yükleme iskeleti: hero + başlık bloğu + satırlar.
class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: [
        ShimmerBox(width: double.infinity, height: 230, radius: 0),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ShimmerBox(width: 110, height: 165, radius: 12),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(width: double.infinity, height: 20, radius: 6),
                    const SizedBox(height: 10),
                    ShimmerBox(width: double.infinity, height: 13, radius: 6),
                    const SizedBox(height: 8),
                    ShimmerBox(width: 140, height: 13, radius: 6),
                    const SizedBox(height: 14),
                    ShimmerBox(width: 90, height: 16, radius: 6),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              ShimmerBox(width: double.infinity, height: 13, radius: 6),
              SizedBox(height: 8),
              ShimmerBox(width: double.infinity, height: 13, radius: 6),
              SizedBox(height: 8),
              ShimmerBox(width: double.infinity, height: 13, radius: 6),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              ShimmerBox(width: 64, height: 32, radius: 16),
              SizedBox(width: 8),
              ShimmerBox(width: 64, height: 32, radius: 16),
              SizedBox(width: 8),
              ShimmerBox(width: 64, height: 32, radius: 16),
            ],
          ),
        ),
      ],
    );
  }
}