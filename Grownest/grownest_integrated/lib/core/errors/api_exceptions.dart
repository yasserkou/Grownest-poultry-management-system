/// استثناءات API المصنَّفة حسب HTTP status code
class ApiException implements Exception {
  final int    statusCode;
  final String message;
  final Map?   errors;

  const ApiException({
    required this.statusCode,
    required this.message,
    this.errors,
  });

  @override
  String toString() => userMessage;

  /// استخراج أول رسالة خطأ من errors map (لعرضها في UI)
  String get userMessage => errors != null ? _firstError() : message;

  String _firstError() {
    for (final val in errors!.values) {
      if (val is List && val.isNotEmpty) return val.first.toString();
      if (val is String) return val;
    }
    return message;
  }
}

/// 400 Bad Request — بيانات غير صالحة
class BadRequestException extends ApiException {
  const BadRequestException(String message, {Map? errors})
      : super(statusCode: 400, message: message, errors: errors);
}

/// 401 Unauthorized — token منتهي أو غير موجود
class UnauthorizedException extends ApiException {
  const UnauthorizedException([String message = 'Authentication required'])
      : super(statusCode: 401, message: message);
}

/// 403 Forbidden — صلاحيات غير كافية
class ForbiddenException extends ApiException {
  const ForbiddenException([String message = 'Permission denied'])
      : super(statusCode: 403, message: message);
}

/// 404 Not Found
class NotFoundException extends ApiException {
  const NotFoundException([String message = 'Resource not found'])
      : super(statusCode: 404, message: message);
}

/// 500+ Server Error
class ServerException extends ApiException {
  const ServerException([String message = 'Server error'])
      : super(statusCode: 500, message: message);
}

/// خطأ شبكة (لا اتصال)
class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'No internet connection']);
  @override
  String toString() => 'NetworkException: $message';
}
