import 'package:dio/dio.dart';

/// Every failure the app shows, in one shape. It mirrors the API's envelope,
/// `{ error: { code, message, details?, requestId } }`, the same one the
/// websites read (docs/17-api-server.md in the website repo).
class ApiError implements Exception {
  const ApiError({required this.code, required this.message, this.status, this.fieldErrors = const {}, this.requestId});

  /// Machine-readable, e.g. `not_found`, `unauthorized`, `network`, `timeout`.
  final String code;

  /// Safe to show to the member.
  final String message;
  final int? status;

  /// Form errors keyed by field name, from `details.fieldErrors`.
  final Map<String, String> fieldErrors;

  /// Quote this when reporting a problem; it matches the server's logs.
  final String? requestId;

  /// No connection, or the server didn't answer: the screen offers Retry (SRS E-09).
  bool get isOffline => code == 'network' || code == 'timeout';
  bool get isUnauthorized => status == 401;

  static const _offline = ApiError(code: 'network', message: "You're offline. Check your connection and try again.");
  static const _timeout = ApiError(code: 'timeout', message: 'The connection is slow. Try again.');
  static const _unknown = ApiError(code: 'unknown', message: 'Something went wrong. Try again.');

  /// Turns any Dio failure into an [ApiError], reading the envelope when there is one.
  factory ApiError.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return _timeout;
      case DioExceptionType.connectionError:
        return _offline;
      default:
        break;
    }
    final status = e.response?.statusCode;
    final body = e.response?.data;
    if (body is Map && body['error'] is Map) {
      final err = body['error'] as Map;
      final details = err['details'];
      final fields = details is Map && details['fieldErrors'] is Map
          ? (details['fieldErrors'] as Map).map((k, v) => MapEntry('$k', '$v'))
          : const <String, String>{};
      return ApiError(
        code: '${err['code'] ?? 'unknown'}',
        message: '${err['message'] ?? _unknown.message}',
        status: status,
        fieldErrors: fields,
        requestId: err['requestId'] as String?,
      );
    }
    return ApiError(code: status == null ? 'unknown' : 'http_$status', message: _unknown.message, status: status);
  }

  @override
  String toString() => 'ApiError($code, $status): $message';
}
