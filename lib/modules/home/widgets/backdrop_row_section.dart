// lib/modules/home/widgets/backdrop_row_section.dart
import 'package:flutter/material.dart';

import '../../../../core/utils/app_navigator.dart';
import '../../../../data/models/media_models.dart';
import 'media_backdrop_card.dart';
import 'section_header.dart';

/// Yatay 16:9 backdrop satırı (backdropRow).
class BackdropRowSection extends StatelessWidget {
  const BackdropRowSection({super.key, required this.section, this.cardWidth = 260});

  final HomeSection section;
  final double cardWidth;

  @override
  Widget build(BuildContext context) {
    final rowHeight = cardWidth * 9 / 16;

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
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: MediaBackdropCard(media: section.items[index], width: cardWidth),
            ),
          ),
        ),
      ],
    );
  }
}