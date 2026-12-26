import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseErrorMapper {
  const SupabaseErrorMapper._();

  static String mapToTranslationKey(Object error, {String? context}) {
    if (error is PostgrestException) {
      switch (error.code) {
        case '42501':
          return 'errors.permission_denied';
        case '23505':
          if (context == 'holiday') return 'errors.duplicate_holiday_date';
          if (context == 'settings') return 'errors.duplicate_settings';
          return 'errors.duplicate_national_id';
        case '23514':
          return context == 'settings'
              ? 'errors.invalid_settings_values'
              : 'errors.invalid_data';
        case 'PGRST116':
          return context == 'settings'
              ? 'errors.settings_not_found'
              : 'errors.employee_not_found';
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

    if (error is SocketException || error is TimeoutException) {
      return 'errors.network_error';
    }

    return 'errors.unexpected_error';
  }

  static Exception mapToException(Object error, {String? context}) {
    return Exception(mapToTranslationKey(error, context: context));
  }
}
