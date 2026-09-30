// ─── Account Port ─────────────────────────────────────────────────
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/domain/models/playback_prefs.dart';

/// The signed-in member's account (docs/04-backend-readiness.md, Account).
/// Plans and purchases are only read here (reader app).
abstract interface class AccountRepository {
  Future<Member> updateName(String name);

  /// Sends a confirmation link to [newEmail]; the email changes once it's
  /// clicked. Needs the current password.
  Future<void> requestEmailChange({required String newEmail, required String password});

  /// Also signs out the member's other devices (the web says so too).
  Future<void> changePassword({required String current, required String next});
  Future<void> signOutEverywhere();

  /// For good. The caller signs out afterwards.
  Future<void> deleteAccount();

  // Device-only settings.
  Future<PlaybackPrefs> playbackPrefs();
  Future<void> savePlaybackPrefs(PlaybackPrefs prefs);
}
