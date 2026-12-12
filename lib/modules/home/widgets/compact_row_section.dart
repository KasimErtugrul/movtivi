// lib/modules/home/widgets/compact_row_section.dart
import 'package:flutter/material.dart';

import '../../../../core/utils/app_navigator.dart';
import '../../../../data/models/media_models.dart';
import 'media_compact_card.dart';
import 'section_header.dart';

/// Küçük kart satırı (compact).
class CompactRowSection extends StatelessWidget {
  const CompactRowSection({super.key, required this.section, this.cardWidth = 92});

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
          height: MediaCompactCard.heightFor(cardWidth),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemExtent: cardWidth + 12,
            itemCount: section.items.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: MediaCompactCard(media: section.items[index], width: cardWidth),
            ),
          ),
        ),
      ],
    );
  }
}