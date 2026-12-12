// lib/core/config/app_config.dart
/// Supabase yapılandırması. Değerler `--dart-define` ile override edilebilir;
/// depodaki varsayılanlar yalnızca anonim istemci anahtarıdır (publishable).
abstract class AppConfig {
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://puijxrlcatryshxvjqdo.supabase.co',
  );

  static const supabaseKey = String.fromEnvironment(
    'SUPABASE_KEY',
    defaultValue: 'sb_publishable_sTqueZWQdohgMCsnsRUVNw_HqL5RyG4',
  );

  /// "Nerede izlenir" bölümündeki platform bağlantıları TR bölgesine kurulur.
  static const watchRegion = 'TR';
}