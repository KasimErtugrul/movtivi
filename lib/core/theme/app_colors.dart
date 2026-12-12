// lib/core/theme/app_colors.dart
import 'package:flutter/material.dart';

/// Koyu, sinematik palet. Poster odaklı ekranda arka plan mümkün olduğunca
/// geri çekilir, altın vurgu yalnızca etkileşimli öğelerde kullanılır.
abstract class AppColors {
  // Zemin
  static const background = Color(0xFF0B0E13);
  static const surface = Color(0xFF141922);
  static const surfaceHigh = Color(0xFF1E2530);
  static const outline = Color(0xFF2A323F);

  // Vurgu
  static const accent = Color(0xFFF5C518);
  static const onAccent = Color(0xFF1A1405);
  static const accentMuted = Color(0x29F5C518); // %16 alfa

  // Metin
  static const textPrimary = Color(0xFFF4F6F8);
  static const textSecondary = Color(0xFF9AA4B2);
  static const textFaint = Color(0xFF5D6673);

  // Durumlar
  static const error = Color(0xFFE5534B);
  static const success = Color(0xFF4CAF7D);
  static const info = Color(0xFF4A9EDB);

  // Poster üstü puan rozeti
  static const ratingBadge = Color(0xE6141922); // %90 alfa
}