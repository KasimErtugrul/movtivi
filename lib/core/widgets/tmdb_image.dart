// lib/core/widgets/tmdb_image.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// TMDB görselleri için ortak widget.
/// URL yoksa ya da yüklenemezse yer tutucu gösterir, taşmaz.
class TmdbImage extends StatelessWidget {
  const TmdbImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.icon = Icons.movie_outlined,
  });

  final String? url;
  final BoxFit fit;
  final double? width;
  final double? height;

  /// Yer tutucuda gösterilen ikon (poster/backdrop/profil farklılaşabilir).
  final IconData icon;

  bool get _hasUrl => url != null && url!.startsWith('http');

  @override
  Widget build(BuildContext context) {
    if (!_hasUrl) return _placeholder();
    return CachedNetworkImage(
      imageUrl: url!,
      fit: fit,
      width: width,
      height: height,
      fadeInDuration: const Duration(milliseconds: 200),
      placeholder: (_, __) => _placeholder(),
      errorWidget: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() => Container(
        width: width,
        height: height,
        color: AppColors.surfaceHigh,
        alignment: Alignment.center,
        child: Icon(icon, color: AppColors.textFaint),
      );
}