import 'dart:async';

import 'package:dio/dio.dart';

import 'package:artistry360_stream/data/services/token_store.dart';

/// Adds the bearer token to every request, and on a 401 refreshes it once and
/// retries. Requests that fail while a refresh is running wait for it rather
/// than each starting their own. If the refresh fails, [onSessionExpired]
/// signs the member out.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({required this.tokens, required this.refreshDio, required this.onSessionExpired});

  final TokenStore tokens;

  /// A separate client without this interceptor, so a refresh never loops.
  final Dio refreshDio;
  final Future<void> Function() onSessionExpired;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = tokens.accessToken;
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final isRetry = err.requestOptions.extra['retried'] == true;
    if (err.response?.statusCode != 401 || isRetry) return handler.next(err);

    final refresh = await tokens.readRefreshToken();
    if (refresh == null) return handler.next(err);

    try {
      // POST auth/refresh with the token in the body: mobile has no cookies.
      final res = await refreshDio.post<Map<String, dynamic>>('/auth/refresh', data: {'refreshToken': refresh});
      final data = res.data?['data'] as Map<String, dynamic>;
      await tokens.save(access: data['accessToken'] as String, refresh: data['refreshToken'] as String);

      final retry = err.requestOptions
        ..headers['Authorization'] = 'Bearer ${tokens.accessToken}'
        ..extra['retried'] = true;
      handler.resolve(await refreshDio.fetch<dynamic>(retry));
    } on DioException {
      await tokens.clear();
      await onSessionExpired();
      handler.next(err);
    }
  }
}
