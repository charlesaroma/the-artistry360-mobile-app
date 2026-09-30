import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../auth/token_store.dart';
import '../env/env.dart';
import 'api_error.dart';
import 'auth_interceptor.dart';

part 'api_client.g.dart';

@Riverpod(keepAlive: true)
TokenStore tokenStore(Ref ref) => TokenStore();

/// Set by the session, so the interceptor can end it when a refresh fails.
@Riverpod(keepAlive: true)
class SessionExpiry extends _$SessionExpiry {
  @override
  Future<void> Function() build() => () async {};
  void set(Future<void> Function() onExpired) => state = onExpired;
}

BaseOptions _options() => BaseOptions(
      baseUrl: Env.apiRoot,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      // Tells the API to return the refresh token in the body, not a cookie.
      headers: const {'X-Client': 'mobile', 'Accept': 'application/json'},
    );

/// The one HTTP client. Repositories are the only callers (docs, section 4).
@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) {
  final dio = Dio(_options());
  dio.interceptors.add(AuthInterceptor(
    tokens: ref.watch(tokenStoreProvider),
    refreshDio: Dio(_options()),
    onSessionExpired: () => ref.read(sessionExpiryProvider)(),
  ));
  return ApiClient(dio);
}

/// Thin wrapper: unwraps `{ data }` and turns every failure into [ApiError].
class ApiClient {
  ApiClient(this.dio);
  final Dio dio;

  Future<T> get<T>(String path, {Map<String, dynamic>? query}) =>
      _send(() => dio.get<Map<String, dynamic>>(path, queryParameters: query));

  Future<T> post<T>(String path, {Object? body}) => _send(() => dio.post<Map<String, dynamic>>(path, data: body));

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
