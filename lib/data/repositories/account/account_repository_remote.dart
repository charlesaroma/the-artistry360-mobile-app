// ─── Account Repository (API) ─────────────────────────────────────
import 'package:artistry360_stream/data/model/member_api_model.dart';
import 'package:artistry360_stream/data/repositories/account/account_repository.dart';
import 'package:artistry360_stream/data/services/api/api_client.dart';
import 'package:artistry360_stream/data/services/api/failure_mapping.dart';
import 'package:artistry360_stream/data/services/playback_prefs_store.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/domain/models/playback_prefs.dart';

/// `auth/me` and friends.
class AccountRepositoryRemote implements AccountRepository {
  AccountRepositoryRemote(this._api, [this._prefs = const PlaybackPrefsStore()]);
  final ApiClient _api;
  final PlaybackPrefsStore _prefs;

  @override
  Future<Member> updateName(String name) =>
      guard(() async => MemberApiModel.fromJson(await _api.patch<Map<String, dynamic>>('/auth/me', body: {'name': name.trim()})).toEntity());

  @override
  Future<void> requestEmailChange({required String newEmail, required String password}) =>
      guard(() => _api.post<dynamic>('/auth/me/email', body: {'email': newEmail.trim(), 'password': password}));

  @override
  Future<void> changePassword({required String current, required String next}) =>
      guard(() => _api.post<dynamic>('/auth/me/password', body: {'current': current, 'next': next}));

  @override
  Future<void> signOutEverywhere() => guard(() => _api.post<dynamic>('/auth/sessions/revoke-all'));

  @override
  Future<void> deleteAccount() => guard(() => _api.delete<dynamic>('/auth/me'));

  @override
  Future<PlaybackPrefs> playbackPrefs() => _prefs.read();

  @override
  Future<void> savePlaybackPrefs(PlaybackPrefs prefs) => _prefs.write(prefs);
}

