import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_error.dart';
import '../../../core/auth/token_store.dart';
import '../../../core/env/env.dart';
import 'member.dart';

part 'auth_repository.g.dart';

/// Signing in and out. The only code that talks to `auth/*`.
abstract class AuthRepository {
  /// The member from a saved session, or null (no session, or it expired).
  Future<Member?> restore();
  Future<Member> signIn({required String email, required String password});
  Future<void> signOut();
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => Env.useMocks
    ? MockAuthRepository()
    : HttpAuthRepository(ref.watch(apiClientProvider), ref.watch(tokenStoreProvider));

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api, this._tokens);
  final ApiClient _api;
  final TokenStore _tokens;

  @override
  Future<Member?> restore() async {
    if (await _tokens.readRefreshToken() == null) return null;
    try {
      // The first call gets a 401 (no access token yet); the interceptor refreshes and retries.
      return Member.fromJson(await _api.get<Map<String, dynamic>>('/auth/me'));
    } on ApiError catch (e) {
      if (e.isUnauthorized) return null;
      rethrow;
    }
  }

  @override
  Future<Member> signIn({required String email, required String password}) async {
    final data = await _api.post<Map<String, dynamic>>('/auth/login', body: {'email': email, 'password': password});
    await _tokens.save(access: data['accessToken'] as String, refresh: data['refreshToken'] as String);
    return Member.fromJson(data['member'] as Map<String, dynamic>);
  }

  @override
  Future<void> signOut() async {
    final refresh = await _tokens.readRefreshToken();
    try {
      if (refresh != null) await _api.post<void>('/auth/logout', body: {'refreshToken': refresh});
    } on ApiError {
      // Signed out locally either way.
    } finally {
      await _tokens.clear();
    }
  }
}

/// Demo sign-in until the API is live: any email and a password of 8+ characters.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;
  static const _key = 'a360.mock_member';

  @override
  Future<Member?> restore() async {
    final raw = await _storage.read(key: _key);
    return raw == null ? null : Member.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<Member> signIn({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (password.length < 8) {
      throw const ApiError(code: 'invalid_credentials', message: "That email and password don't match.", status: 401);
    }
    final member = Member(id: 'm_demo', name: email.split('@').first, email: email.trim().toLowerCase());
    await _storage.write(key: _key, value: jsonEncode(member.toJson()));
    return member;
  }

  @override
  Future<void> signOut() => _storage.delete(key: _key);
}
