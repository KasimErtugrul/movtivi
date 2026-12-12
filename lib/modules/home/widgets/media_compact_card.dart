// lib/modules/home/widgets/media_compact_card.dart
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_navigator.dart';
import '../../../../core/widgets/tmdb_image.dart';
import '../../../../data/models/media_models.dart';

/// Küçük kart (compact bölümleri): dar poster + tek satır başlık.
class MediaCompactCard extends StatelessWidget {
  const MediaCompactCard({super.key, required this.media, this.width = 92});

  final MediaCard media;
  final double width;

  static const _textBlockHeight = 22.0;

  static double heightFor(double width) => width * 1.5 + _textBlockHeight;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => AppNavigator.openDetail(media.type, media.id),
      child: SizedBox(
        width: width,
        height: heightFor(width),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: width,
                height: width * 1.5,
                child: TmdbImage(url: media.posterUrl),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              media.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}