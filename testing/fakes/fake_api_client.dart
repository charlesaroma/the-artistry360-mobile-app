// ─── Fake API Client ──────────────────────────────────────────────
import 'package:dio/dio.dart';

import 'package:artistry360_stream/data/services/api/api_client.dart';
import 'package:artistry360_stream/data/services/api/api_error.dart';

/// Answers from a map of `'GET /path'` → JSON (the `data` part of the API's
/// envelope), or throws [error]. Records every call, to check what a
/// remote repository sent.
class FakeApiClient extends ApiClient {
  FakeApiClient({this.responses = const {}, this.error}) : super(Dio());

  final Map<String, Object?> responses;
  final ApiError? error;
  final calls = <(String, Object?)>[];

  Future<T> _answer<T>(String method, String path, [Object? body]) async {
    calls.add(('$method $path', body));
    if (error != null) throw error!;
    return responses['$method $path'] as T;
  }

  @override
  Future<T> get<T>(String path, {Map<String, dynamic>? query}) => _answer('GET', path);
  @override
  Future<T> post<T>(String path, {Object? body}) => _answer('POST', path, body);
  @override
  Future<T> put<T>(String path, {Object? body}) => _answer('PUT', path, body);
  @override
  Future<T> patch<T>(String path, {Object? body}) => _answer('PATCH', path, body);
  @override
  Future<T> delete<T>(String path) => _answer('DELETE', path);
}
