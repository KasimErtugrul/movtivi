// lib/modules/home/widgets/top10_section.dart
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_navigator.dart';
import '../../../../core/widgets/tmdb_image.dart';
import '../../../../data/models/media_models.dart';
import 'section_header.dart';

/// Büyük sıra numaralı bölüm (top10).
class Top10Section extends StatelessWidget {
  const Top10Section({super.key, required this.section});

  final HomeSection section;

  @override
  Widget build(BuildContext context) {
    const posterWidth = 104.0;
    const numberOffset = 34.0;
    final cardWidth = posterWidth + numberOffset;
    final rowHeight = posterWidth * 1.5 + 24;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: section.title,
          subtitle: section.subtitle,
          onViewAll: () => AppNavigator.openList(section.slug, section.title),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: rowHeight,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemExtent: cardWidth + 12,
            itemCount: section.items.length,
            itemBuilder: (context, index) => Top10Card(
              media: section.items[index],
              rank: index + 1,
              posterWidth: posterWidth,
              numberOffset: numberOffset,
            ),
          ),
        ),
      ],
    );
  }
}

class Top10Card extends StatelessWidget {
  const Top10Card({
    super.key,
    required this.media,
    required this.rank,
    required this.posterWidth,
    required this.numberOffset,
  });

  final MediaCard media;
  final int rank;
  final double posterWidth;
  final double numberOffset;

  @override
  Widget build(BuildContext context) {
    final posterHeight = posterWidth * 1.5;
    return GestureDetector(
      onTap: () => AppNavigator.openDetail(media.type, media.id),
      child: SizedBox(
        width: posterWidth + numberOffset,
        height: posterHeight + 24,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: numberOffset,
              top: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: posterWidth,
                      height: posterHeight,
                      child: TmdbImage(url: media.posterUrl),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: posterWidth,
                    child: Text(
                      media.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              child: Text(
                '$rank',
                style: const TextStyle(
                  fontSize: 64,
                  height: 1.0,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textFaint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}