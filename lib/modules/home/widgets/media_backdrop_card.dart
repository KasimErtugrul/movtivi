// lib/modules/home/widgets/media_backdrop_card.dart
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_navigator.dart';
import '../../../../core/widgets/tmdb_image.dart';
import '../../../../data/models/media_models.dart';
import 'rating_badge.dart';

/// 16:9 backdrop kartı; başlık ve puan görselin üstünde gösterilir.
class MediaBackdropCard extends StatelessWidget {
  const MediaBackdropCard({super.key, required this.media, this.width = 260});

  final MediaCard media;
  final double width;

  @override
  Widget build(BuildContext context) {
    final height = width * 9 / 16;
    return GestureDetector(
      onTap: () => AppNavigator.openDetail(media.type, media.id),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              TmdbImage(url: media.backdropUrl, icon: Icons.theaters_rounded),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.center,
                    colors: [Color(0xCC0B0E13), Colors.transparent],
                  ),
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Text(
                  media.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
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
    );
  }
}