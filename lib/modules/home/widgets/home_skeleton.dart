// lib/modules/home/widgets/home_skeleton.dart
import 'package:flutter/material.dart';

import '../../../../core/widgets/app_shimmer.dart';

/// Ana sayfa ilk yükleme iskeleti: filtre + hero + iki satır.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        ShimmerBox(width: width - 32, height: 44, radius: 12),
        const SizedBox(height: 20),
        ShimmerBox(width: width - 32, height: (width - 32) * 0.5, radius: 14),
        const SizedBox(height: 28),
        ShimmerBox(width: 180, height: 20, radius: 6),
        const SizedBox(height: 12),
        const PosterRowShimmer(),
        const SizedBox(height: 28),
        ShimmerBox(width: 160, height: 20, radius: 6),
        const SizedBox(height: 12),
        const BackdropRowShimmer(),
      ],
    );
  }
}