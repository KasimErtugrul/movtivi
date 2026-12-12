// lib/modules/home/widgets/poster_row_section.dart
import 'package:flutter/material.dart';

import '../../../../core/utils/app_navigator.dart';
import '../../../../data/models/media_models.dart';
import 'media_poster_card.dart';
import 'section_header.dart';

/// Yatay 2:3 poster satırı (posterRow).
class PosterRowSection extends StatelessWidget {
  const PosterRowSection({super.key, required this.section, this.cardWidth = 120});

  final HomeSection section;
  final double cardWidth;

  @override
  Widget build(BuildContext context) {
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
          height: MediaPosterCard.heightFor(cardWidth),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemExtent: cardWidth + 12,
            itemCount: section.items.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: MediaPosterCard(media: section.items[index], width: cardWidth),
            ),
          ),
        ),
      ],
    );
  }
}