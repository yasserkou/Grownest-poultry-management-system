import 'package:flutter/foundation.dart';
import 'failure.dart';
import 'api_exceptions.dart';

class ErrorHandler {
  ErrorHandler._();

  static Failure handle(dynamic error) {
    debugPrint('[ErrorHandler] $error');
    if (error is ApiException) return CacheFailure(error.message);
    if (error is Exception) return UnknownFailure(error.toString());
    return const UnknownFailure();
  }

  static String toMessage(dynamic error) {
    if (error is Failure) return error.message;
    if (error is Exception) return error.toString();
    return 'Une erreur inattendue est survenue';
  }
}
