// lib/modules/search/widgets/search_result_tile.dart
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_navigator.dart';
import '../../../core/widgets/tmdb_image.dart';
import '../../../data/models/media_models.dart';
import '../../home/widgets/rating_badge.dart';

/// Arama sonucu satırı: küçük poster + başlık + yıl/tür + puan.
class SearchResultTile extends StatelessWidget {
  const SearchResultTile({super.key, required this.media});

  final MediaCard media;

  String get _typeLabel => media.type == MediaType.tv ? 'Dizi' : 'Film';

  String get _subtitle {
    final year = media.year?.toString();
    return year == null ? _typeLabel : '$year · $_typeLabel';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => AppNavigator.openDetail(media.type, media.id),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 54,
                height: 81,
                child: TmdbImage(url: media.posterUrl),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    media.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (media.voteAverage > 0) ...[
              const SizedBox(width: 10),
              RatingBadge(vote: media.voteAverage),
            ],
          ],
        ),
      ),
    );
  }
}