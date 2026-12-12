// lib/core/widgets/app_shimmer.dart
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_colors.dart';

/// Yükleme iskeletleri için ortak parlayan kutu.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.radius = 10,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceHigh,
      highlightColor: AppColors.outline,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(width: width, height: height),
      ),
    );
  }
}

/// 2:3 poster kartı iskeleti.
class PosterCardShimmer extends StatelessWidget {
  const PosterCardShimmer({super.key, this.width = 120});

  final double width;

  @override
  Widget build(BuildContext context) {
    final posterHeight = width * 1.5;
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: width, height: posterHeight, radius: 12),
          const SizedBox(height: 8),
          ShimmerBox(width: width * 0.85, height: 12, radius: 6),
          const SizedBox(height: 6),
          ShimmerBox(width: width * 0.55, height: 10, radius: 5),
        ],
      ),
    );
  }
}

/// Yatay poster satırı iskeleti (posterRow / compact bölümleri).
class PosterRowShimmer extends StatelessWidget {
  const PosterRowShimmer({super.key, this.cardWidth = 120});

  final double cardWidth;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: SizedBox(
        height: cardWidth * 1.5 + 34,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: 6,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, __) => PosterCardShimmer(width: cardWidth),
        ),
      ),
    );
  }
}

/// 16:9 backdrop satırı iskeleti (backdropRow / hero bölümleri).
class BackdropRowShimmer extends StatelessWidget {
  const BackdropRowShimmer({super.key, this.cardWidth = 260});

  final double cardWidth;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: SizedBox(
        height: cardWidth * 9 / 16 + 34,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: 3,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, __) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerBox(width: cardWidth, height: cardWidth * 9 / 16, radius: 12),
              const SizedBox(height: 8),
              ShimmerBox(width: cardWidth * 0.6, height: 12, radius: 6),
            ],
          ),
        ),
      ),
    );
  }
}

/// Izgara iskeleti (liste ekranı).
class PosterGridShimmer extends StatelessWidget {
  const PosterGridShimmer({super.key, this.columns = 3, this.itemCount = 9});

  final int columns;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final cardWidth = (constraints.maxWidth - gap * (columns - 1) - 32) / columns;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 16,
            crossAxisSpacing: gap,
            childAspectRatio: cardWidth / (cardWidth * 1.5 + 34),
          ),
          itemCount: itemCount,
          itemBuilder: (_, __) => Center(child: PosterCardShimmer(width: cardWidth)),
        );
      },
    );
  }
}