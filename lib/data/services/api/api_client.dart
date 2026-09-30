// ─── API Client ───────────────────────────────────────────────────
// The one HTTP client to the shared Node API. Repositories (remote) are its
// only callers. Built in config/dependencies.dart for the running flavor.
import 'package:dio/dio.dart';

import 'package:artistry360_stream/data/services/api/api_error.dart';
import 'package:artistry360_stream/data/services/api/auth_interceptor.dart';
import 'package:artistry360_stream/data/services/token_store.dart';

/// Thin wrapper: unwraps `{ data }` and turns every failure into [ApiError].
class ApiClient {
  ApiClient(this.dio);

  /// A client for [apiRoot] that signs requests with the member's token,
  /// refreshes it on a 401, and calls [onSessionExpired] when that fails.
  factory ApiClient.create({required String apiRoot, required TokenStore tokens, required Future<void> Function() onSessionExpired}) {
    BaseOptions options() => BaseOptions(
          baseUrl: apiRoot,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 20),
          // Tells the API to return the refresh token in the body, not a cookie.
          headers: const {'X-Client': 'mobile', 'Accept': 'application/json'},
        );
    final dio = Dio(options())..interceptors.add(AuthInterceptor(tokens: tokens, refreshDio: Dio(options()), onSessionExpired: onSessionExpired));
    return ApiClient(dio);
  }

  final Dio dio;

  Future<T> get<T>(String path, {Map<String, dynamic>? query}) =>
      _send(() => dio.get<Map<String, dynamic>>(path, queryParameters: query));

  Future<T> post<T>(String path, {Object? body}) => _send(() => dio.post<Map<String, dynamic>>(path, data: body));

  Future<T> put<T>(String path, {Object? body}) => _send(() => dio.put<Map<String, dynamic>>(path, data: body));

  Future<T> patch<T>(String path, {Object? body}) => _send(() => dio.patch<Map<String, dynamic>>(path, data: body));

  Future<T> delete<T>(String path) => _send(() => dio.delete<Map<String, dynamic>>(path));

  Future<T> _send<T>(Future<Response<Map<String, dynamic>>> Function() call) async {
    try {
      final res = await call();
      return res.data?['data'] as T;
    } on DioException catch (e) {
      throw ApiError.fromDio(e);
    }
  }
}
