// lib/core/utils/formatters.dart
/// Model alanlarını kullanıcıya gösterilecek Türkçe metinlere çevirir.
abstract class Formatters {
  /// dakika → "1 sa 42 dk" biçimi.
  static String? runtimeText(int? minutes) {
    if (minutes == null || minutes <= 0) return null;
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '$m dk';
    if (m == 0) return '$h sa';
    return '$h sa $m dk';
  }

  /// "2024" biçiminde yıl; tarih yoksa null.
  static String? yearText(DateTime? date) => date?.year.toString();

  /// "8.3" biçiminde puan; puan yoksa "–".
  static String voteText(double vote) => vote <= 0 ? '–' : vote.toStringAsFixed(1);

  /// "2 sezon 10 bölüm" biçimi; hiçbiri yoksa null.
  static String? seasonEpisodeText(int? seasons, int? episodes) {
    final parts = <String>[
      if (seasons != null && seasons > 0) '$seasons sezon',
      if (episodes != null && episodes > 0) '$episodes bölüm',
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  /// Kullanıcı işaretleri için "tip: kimlik" anahtarı (ör. "movie:603").
  static String mediaKey(String type, int id) => '$type:$id';
}