// ─── Account Repository (API) ─────────────────────────────────────
import 'package:artistry360_stream/data/model/account_api_model.dart';
import 'package:artistry360_stream/data/model/member_api_model.dart';
import 'package:artistry360_stream/data/repositories/account/account_repository.dart';
import 'package:artistry360_stream/data/services/api/api_client.dart';
import 'package:artistry360_stream/data/services/api/failure_mapping.dart';
import 'package:artistry360_stream/data/services/playback_prefs_store.dart';
import 'package:artistry360_stream/domain/models/account.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/domain/models/playback_prefs.dart';

/// `auth/me/*`, `auth/sessions`, `me/notification-preferences` and
/// `support/reports` (docs/06-account.md, API to add).
class AccountRepositoryRemote implements AccountRepository {
  AccountRepositoryRemote(this._api, [this._prefs = const PlaybackPrefsStore()]);
  final ApiClient _api;
  final PlaybackPrefsStore _prefs;

  Future<Member> _member(Future<Map<String, dynamic>> call) => guard(() async => MemberApiModel.fromJson(await call).toEntity());

  // ── Profile ──

  @override
  Future<Member> updateName(String name) => _member(_api.patch('/auth/me', body: {'name': name.trim()}));

  @override
  Future<void> requestEmailChange({required String newEmail, required String password}) =>
      guard(() => _api.post<dynamic>('/auth/me/email', body: {'email': newEmail.trim(), 'password': password}));

  @override
  Future<Member> confirmEmailChange({required String newEmail, required String code}) =>
      _member(_api.post('/auth/me/email/verify', body: {'email': newEmail.trim(), 'code': code.trim()}));

  @override
  Future<void> requestPhoneChange(String phone) => guard(() => _api.post<dynamic>('/auth/me/phone', body: {'phone': phone}));

  @override
  Future<Member> confirmPhoneChange({required String phone, required String code}) =>
      _member(_api.post('/auth/me/phone/verify', body: {'phone': phone, 'code': code.trim()}));

  @override
  Future<Member> setPassword({String? current, required String next}) =>
      _member(_api.post('/auth/me/password', body: {'current': ?current, 'next': next}));

  // ── Sign-in methods ──

  // Connecting needs Google's and Apple's sign-in SDKs, which wait for the
  // Client's developer accounts (docs/01, open items).
  @override
  Future<Member> connect(SignInMethod method) async => throw Invalid("Connecting ${method.name[0].toUpperCase()}${method.name.substring(1)} isn't set up yet.");

  @override
  Future<Member> disconnect(SignInMethod method) => _member(_api.delete('/auth/me/providers/${method.name}'));

  // ── Devices ──

  @override
  Future<List<DeviceSession>> sessions() => guard(() async => [
        for (final j in await _api.get<List<dynamic>>('/auth/sessions')) DeviceSessionApiModel.fromJson(j as Map<String, dynamic>).toEntity(),
      ]);

  @override
  Future<void> signOutSession(String id) => guard(() => _api.delete<dynamic>('/auth/sessions/${Uri.encodeComponent(id)}'));

  @override
  Future<void> signOutEverywhere() => guard(() => _api.post<dynamic>('/auth/sessions/revoke-all'));

  // ── Notifications ──

  @override
  Future<NotificationPrefs> notificationPrefs() =>
      guard(() async => NotificationPrefsApiModel.fromJson(await _api.get<Map<String, dynamic>>('/me/notification-preferences')).toEntity());

  @override
  Future<void> saveNotificationPrefs(NotificationPrefs prefs) =>
      guard(() => _api.put<dynamic>('/me/notification-preferences', body: NotificationPrefsApiModel.fromEntity(prefs).toJson()));

  // ── Help and privacy ──

  @override
  Future<void> reportProblem(String message, {required String diagnostics}) =>
      guard(() => _api.post<dynamic>('/support/reports', body: {'message': message.trim(), 'diagnostics': diagnostics}));

  @override
  Future<void> deleteAccount({String? password}) => guard(() => _api.post<dynamic>('/auth/me/delete', body: {'password': ?password, 'confirm': 'DELETE'}));

  // ── This phone ──

  @override
  Future<PlaybackPrefs> playbackPrefs() => _prefs.read();

  @override
  Future<void> savePlaybackPrefs(PlaybackPrefs prefs) => _prefs.write(prefs);
}
