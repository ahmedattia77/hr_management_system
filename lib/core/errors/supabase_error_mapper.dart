import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseErrorMapper {
  const SupabaseErrorMapper._();

  static String mapToTranslationKey(Object error) {
    if (error is PostgrestException) {
      switch (error.code) {
        case '42501':
          return 'errors.permission_denied';
        case '23505':
          return 'errors.duplicate_national_id';
        case '23514':
          return 'errors.invalid_data';
        case 'PGRST116':
          return 'errors.employee_not_found';
        case '23503':
          return 'errors.foreign_key_violation';
        case '22P02':
          return 'errors.invalid_input_syntax';
        default:
          return error.message.isNotEmpty
              ? error.message
              : 'errors.unexpected_error';
      }
    }

    if (error is AuthException) {
      return 'errors.auth_error';
    }

    return 'errors.unexpected_error';
  }

  static Exception mapToException(Object error) {
    return Exception(mapToTranslationKey(error));
  }
}
