// ─── Auth (API) ───────────────────────────────────────────────────
import 'package:artistry360_stream/data/model/member_api_model.dart';
import 'package:artistry360_stream/data/repositories/auth/auth_repository.dart';
import 'package:artistry360_stream/data/services/api/api_client.dart';
import 'package:artistry360_stream/data/services/api/failure_mapping.dart';
import 'package:artistry360_stream/data/services/token_store.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/member.dart';

/// Sign-in against the API (`auth/*`). Tokens go to [TokenStore]; errors
/// leave as domain failures.
class AuthRepositoryRemote implements AuthRepository {
  AuthRepositoryRemote(this._api, this._tokens);
  final ApiClient _api;
  final TokenStore _tokens;

  @override
  Future<Member?> restore() async {
    if (await _tokens.readRefreshToken() == null) return null;
    try {
      // No access token yet: the interceptor refreshes on the 401 and retries.
      return await guard(() async => MemberApiModel.fromJson(await _api.get<Map<String, dynamic>>('/auth/me')).toEntity());
    } on Unauthorized {
      return null;
    }
  }

  /// Every sign-in answers `{ accessToken, refreshToken, member }`.
  Future<Member> _session(String path, Map<String, dynamic> body) => guard(() async {
        final data = await _api.post<Map<String, dynamic>>(path, body: body);
        await _tokens.save(access: data['accessToken'] as String, refresh: data['refreshToken'] as String);
        return MemberApiModel.fromJson(data['member'] as Map<String, dynamic>).toEntity();
      });

  @override
  Future<Member> signIn({required String email, required String password}) =>
      _session('/auth/login', {'email': email.trim(), 'password': password});

  @override
  Future<Member> signUp({required String name, required String email, required String password}) =>
      _session('/auth/register', {'name': name.trim(), 'email': email.trim(), 'password': password});

  // Google and Apple need the Client's developer accounts (docs/01, open
  // items). Until then they say so instead of failing strangely.
  @override
  Future<Member> signInWithGoogle() async => throw const Invalid("Google sign-in isn't set up yet. Use your email for now.");

  @override
  Future<Member> signInWithApple() async => throw const Invalid("Apple sign-in isn't set up yet. Use your email for now.");

  @override
  Future<void> requestOtp(String phone) => guard(() => _api.post<dynamic>('/auth/otp/request', body: {'phone': phone}));

  @override
  Future<Member> verifyOtp({required String phone, required String code}) => _session('/auth/otp/verify', {'phone': phone, 'code': code.trim()});

  @override
  Future<void> requestPasswordReset(String email) => guard(() => _api.post<dynamic>('/auth/password/forgot', body: {'email': email.trim()}));

  @override
  Future<void> signOut() async {
    final refresh = await _tokens.readRefreshToken();
    try {
      if (refresh != null) await guard(() => _api.post<void>('/auth/logout', body: {'refreshToken': refresh}));
    } on Failure {
      // Signed out on this device either way.
    } finally {
      await _tokens.clear();
    }
  }
}
