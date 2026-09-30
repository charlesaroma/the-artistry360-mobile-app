import '../../../core/api/api_client.dart';
import '../../../core/api/failure_mapping.dart';
import '../../../core/auth/token_store.dart';
import '../../../core/errors/failure.dart';
import '../domain/auth_repository.dart';
import '../domain/member.dart';
import 'member_dto.dart';

/// Sign-in against the API (`auth/*`). Tokens go to [TokenStore]; errors
/// leave as domain failures.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._api, this._tokens);
  final ApiClient _api;
  final TokenStore _tokens;

  @override
  Future<Member?> restore() async {
    if (await _tokens.readRefreshToken() == null) return null;
    try {
      // No access token yet: the interceptor refreshes on the 401 and retries.
      return await guard(() async => MemberDto.fromJson(await _api.get<Map<String, dynamic>>('/auth/me')).toEntity());
    } on Unauthorized {
      return null;
    }
  }

  @override
  Future<Member> signIn({required String email, required String password}) => guard(() async {
        final data = await _api.post<Map<String, dynamic>>('/auth/login', body: {'email': email, 'password': password});
        await _tokens.save(access: data['accessToken'] as String, refresh: data['refreshToken'] as String);
        return MemberDto.fromJson(data['member'] as Map<String, dynamic>).toEntity();
      });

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
