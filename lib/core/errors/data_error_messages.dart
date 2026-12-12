// lib/core/errors/data_error_messages.dart
import '../../data/datasources/supabase_guard.dart';

/// Her `DataErrorType` için kullanıcıya gösterilen Türkçe mesaj.
abstract class DataErrorMessages {
  static const Map<DataErrorType, String> _messages = {
    DataErrorType.unauthorized:
        'Oturum açılamadı. Lütfen tekrar deneyin.',
    DataErrorType.rateLimited:
        'Şu anda çok fazla istek var. Lütfen kısa bir süre sonra tekrar deneyin.',
    DataErrorType.notFound:
        'Aradığınız içerik bulunamadı.',
    DataErrorType.badRequest:
        'İstek yerine getirilemedi. Lütfen tekrar deneyin.',
    DataErrorType.server:
        'Sunucuda bir sorun oluştu. Lütfen tekrar deneyin.',
    DataErrorType.timeout:
        'İstek zaman aşımına uğradı. İnternet bağlantınızı kontrol edin.',
    DataErrorType.unknown:
        'Beklenmeyen bir hata oluştu. İnternet bağlantınızı kontrol edin.',
  };

  static String message(DataErrorType type) => _messages[type]!;

  /// Herhangi bir hata nesnesinden kullanıcı mesajı üretir.
  static String fromError(Object error) =>
      error is DataException ? message(error.type) : message(DataErrorType.unknown);
}