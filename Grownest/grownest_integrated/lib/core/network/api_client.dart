import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../errors/api_exceptions.dart';

/// ─────────────────────────────────────────────────────────────
/// ApiClient
/// ─────────────────────────────────────────────────────────────
/// HTTP client يتعامل مع:
///   • إضافة Authorization: Bearer <token> تلقائياً
///   • تحليل responses الموحّدة { "success": true/false, "data": ... }
///   • رمي ApiException عند أخطاء 400/401/403/404/500
///   • إعادة المحاولة عند 401 عبر TokenRefresher
/// ─────────────────────────────────────────────────────────────
class ApiClient {
  final TokenProvider _tokenProvider;
  final http.Client   _httpClient;

  ApiClient({
    required TokenProvider tokenProvider,
    http.Client? httpClient,
  })  : _tokenProvider = tokenProvider,
        _httpClient    = httpClient ?? http.Client();

  // ── Headers ────────────────────────────────────────────────
  Future<Map<String, String>> _headers({bool withAuth = true}) async {
    final headers = <String, String>{
      HttpHeaders.contentTypeHeader:  'application/json',
      HttpHeaders.acceptHeader:       'application/json',
    };
    if (withAuth) {
      final token = await _tokenProvider.getAccessToken();
      if (token != null && token.isNotEmpty) {
        headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
      }
    }
    return headers;
  }

  // ── URI builder ────────────────────────────────────────────
  Uri _uri(String path, [Map<String, String>? queryParams]) {
    final base = Uri.parse(ApiConstants.baseUrl);
    return Uri(
      scheme: base.scheme,
      host:   base.host,
      port:   base.port,
      path:   path,
      queryParameters: queryParams?.isNotEmpty == true ? queryParams : null,
    );
  }

  // ── GET ────────────────────────────────────────────────────
  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParams,
    bool withAuth = true,
  }) async {
    final response = await _httpClient
        .get(_uri(path, queryParams), headers: await _headers(withAuth: withAuth))
        .timeout(ApiConstants.receiveTimeout);
    return _handleResponse(response);
  }

  // ── POST ───────────────────────────────────────────────────
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool withAuth = true,
  }) async {
    final response = await _httpClient
        .post(
          _uri(path),
          headers: await _headers(withAuth: withAuth),
          body:    body != null ? jsonEncode(body) : null,
        )
        .timeout(ApiConstants.receiveTimeout);
    return _handleResponse(response);
  }

  // ── PUT ────────────────────────────────────────────────────
  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    bool withAuth = true,
  }) async {
    final response = await _httpClient
        .put(
          _uri(path),
          headers: await _headers(withAuth: withAuth),
          body:    body != null ? jsonEncode(body) : null,
        )
        .timeout(ApiConstants.receiveTimeout);
    return _handleResponse(response);
  }

  // ── PATCH ──────────────────────────────────────────────────
  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? body,
    bool withAuth = true,
  }) async {
    final response = await _httpClient
        .patch(
          _uri(path),
          headers: await _headers(withAuth: withAuth),
          body:    body != null ? jsonEncode(body) : null,
        )
        .timeout(ApiConstants.receiveTimeout);
    return _handleResponse(response);
  }

  // ── DELETE ─────────────────────────────────────────────────
  Future<dynamic> delete(
    String path, {
    bool withAuth = true,
  }) async {
    final response = await _httpClient
        .delete(_uri(path), headers: await _headers(withAuth: withAuth))
        .timeout(ApiConstants.receiveTimeout);
    return _handleResponse(response);
  }

  // ── Response handler ───────────────────────────────────────
  /// يُحلّل response الموحّد: { "success": bool, "data": ... }
  /// وكذلك responses Djoser القياسية (تُرجع مباشرة بدون wrapper)
  dynamic _handleResponse(http.Response response) {
    debugPrint('STATUS: ${response.statusCode}');
    debugPrint('BODY: ${response.body}');
    debugPrint('URL: ${response.request?.url}');

    if (response.statusCode == 204) return null; // No Content

    late dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      throw ApiException(
        statusCode: response.statusCode,
        message:    'Invalid JSON response',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      // GrowNest wrapper: { "success": true, "data": ... }
      if (decoded is Map && decoded.containsKey('success')) {
        if (decoded['success'] == true) {
          return decoded['data'];
        } else {
          throw ApiException(
            statusCode: response.statusCode,
            message:    decoded['message']?.toString() ?? 'Request failed',
            errors:     decoded['errors'] as Map?,
          );
        }
      }
      // Djoser / SimpleJWT responses (لا wrapper)
      return decoded;
    }

    // ── Error responses ──────────────────────────────────────
    String message = 'Request failed';
    if (decoded is Map) {
      // Djoser format: { "email": ["..."], "non_field_errors": ["..."] }
      // GrowNest format: { "success": false, "message": "...", "errors": {...} }
      message = decoded['message']?.toString()
          ?? decoded['detail']?.toString()
          ?? decoded['non_field_errors']?.toString()
          ?? _extractFirstError(decoded)
          ?? 'Error ${response.statusCode}';
    }

    switch (response.statusCode) {
      case 400: throw BadRequestException(message, errors: decoded is Map ? decoded : null);
      case 401: throw UnauthorizedException(message);
      case 403: throw ForbiddenException(message);
      case 404: throw NotFoundException(message);
      case 500:
      case 502:
      case 503: throw ServerException(message);
      default:  throw ApiException(statusCode: response.statusCode, message: message);
    }
  }

  String? _extractFirstError(Map decoded) {
    for (final val in decoded.values) {
      if (val is List && val.isNotEmpty) return val.first.toString();
      if (val is String) return val;
    }
    return null;
  }
}

/// Interface لتوفير tokens — مُنفَّذة من TokenService
abstract class TokenProvider {
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> saveTokens({required String access, required String refresh});
  Future<void> clearTokens();
}
