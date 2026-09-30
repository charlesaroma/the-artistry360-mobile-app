// ─── Account Repository ───────────────────────────────────────────
import 'package:artistry360_stream/domain/models/account.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/domain/models/playback_prefs.dart';

/// The signed-in member's account (docs/06-account.md). Changes to how they
/// sign in are checked twice: the password (or a code) here, and the server
/// enforces it again. Methods that change the member return the member as
/// the server now sees them.
abstract interface class AccountRepository {
  // ── Profile ──
  Future<Member> updateName(String name);

  /// Step 1: the password, then a 6-digit code goes to [newEmail].
  Future<void> requestEmailChange({required String newEmail, required String password});

  /// Step 2: the code from that email. The old address is told.
  Future<Member> confirmEmailChange({required String newEmail, required String code});

  Future<void> requestPhoneChange(String phone);
  Future<Member> confirmPhoneChange({required String phone, required String code});

  /// [current] is null when setting a first password (joined with Google,
  /// Apple or phone). Signs out the member's other devices.
  Future<Member> setPassword({String? current, required String next});

  // ── Sign-in methods ──
  Future<Member> connect(SignInMethod method);
  Future<Member> disconnect(SignInMethod method);

  // ── Devices ──
  Future<List<DeviceSession>> sessions();
  Future<void> signOutSession(String id);

  /// Every device, this one included.
  Future<void> signOutEverywhere();

  // ── Notifications ──
  Future<NotificationPrefs> notificationPrefs();
  Future<void> saveNotificationPrefs(NotificationPrefs prefs);

  // ── Help ──
  Future<void> reportProblem(String message, {required String diagnostics});

  // ── Privacy ──
  /// For good. [password] for members who have one. The caller signs out.
  Future<void> deleteAccount({String? password});

  // ── This phone only ──
  Future<PlaybackPrefs> playbackPrefs();
  Future<void> savePlaybackPrefs(PlaybackPrefs prefs);
}
