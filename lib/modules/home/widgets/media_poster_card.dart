// lib/modules/home/widgets/media_poster_card.dart
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_navigator.dart';
import '../../../../core/widgets/tmdb_image.dart';
import '../../../../data/models/media_models.dart';
import 'rating_badge.dart';

/// 2:3 poster kartı (posterRow ve compact satırlarının temeli).
class MediaPosterCard extends StatelessWidget {
  const MediaPosterCard({super.key, required this.media, this.width = 120});

  final MediaCard media;
  final double width;

  /// Başlık (2 satır) + yıl satırı için ayrılan alan.
  static const _textBlockHeight = 60.0;

  /// Satır yüksekliğini dışarıya hesaplamak için.
  static double heightFor(double width) => width * 1.5 + _textBlockHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: heightFor(width),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => AppNavigator.openDetail(media.type, media.id),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: width,
                height: width * 1.5,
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
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}