// ─── Account Repository (demo) ────────────────────────────────────
import 'package:shared_preferences/shared_preferences.dart';

import 'package:artistry360_stream/data/repositories/account/account_repository.dart';
import 'package:artistry360_stream/data/services/demo_assets.dart';
import 'package:artistry360_stream/data/services/demo_member_store.dart';
import 'package:artistry360_stream/data/services/playback_prefs_store.dart';
import 'package:artistry360_stream/domain/models/account.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/domain/models/playback_prefs.dart';
import 'package:artistry360_stream/domain/use_cases/validate_input.dart';

/// Checks input like the server, then changes the demo member. Codes are
/// always 123456; any password of 8+ characters counts as right.
class AccountRepositoryLocal implements AccountRepository {
  AccountRepositoryLocal(this._members, [this._prefs = const PlaybackPrefsStore()]);
  final DemoMemberStore _members;
  final PlaybackPrefsStore _prefs;
  static const code = '123456';

  final _signedOut = <String>{};

  Member _me() => _members.current ?? (throw const Unauthorized());

  void _checkPassword(String? password, {String field = 'password'}) {
    if (passwordProblem(password ?? '') != null) throw Invalid("That password isn't right.", fieldErrors: {field: "That password isn't right."});
  }

  void _checkCode(String c) {
    if (c.trim() != code) throw const Invalid("That code isn't right. Check the message and try again.", fieldErrors: {'code': "That code isn't right."});
  }

  // ── Profile ──

  @override
  Future<Member> updateName(String name) async {
    if (nameProblem(name) case final p?) throw Invalid(p, fieldErrors: {'name': p});
    await demoLatency();
    return _members.save(_me().copyWith(name: name.trim()));
  }

  @override
  Future<void> requestEmailChange({required String newEmail, required String password}) async {
    final me = _me();
    if (emailProblem(newEmail) case final p?) throw Invalid(p, fieldErrors: {'email': p});
    if (newEmail.trim().toLowerCase() == me.email) throw const Invalid("That's already your email.", fieldErrors: {'email': "That's already your email."});
    if (me.hasPassword) _checkPassword(password);
    await demoLatency();
  }

  @override
  Future<Member> confirmEmailChange({required String newEmail, required String code}) async {
    _checkCode(code);
    await demoLatency();
    return _members.save(_me().copyWith(email: newEmail.trim().toLowerCase()));
  }

  @override
  Future<void> requestPhoneChange(String phone) async {
    _me();
    if (normalizePhone(phone) == null) throw const Invalid('Enter a Ugandan mobile number, like 0772 123 456.', fieldErrors: {'phone': 'Enter a Ugandan mobile number.'});
    await demoLatency();
  }

  @override
  Future<Member> confirmPhoneChange({required String phone, required String code}) async {
    _checkCode(code);
    await demoLatency();
    final me = _me();
    return _members.save(me.copyWith(phone: normalizePhone(phone), methods: {...me.methods, SignInMethod.phone}));
  }

  @override
  Future<Member> setPassword({String? current, required String next}) async {
    final me = _me();
    if (me.hasPassword) _checkPassword(current, field: 'current');
    if (passwordProblem(next) case final p?) throw Invalid(p, fieldErrors: {'next': p});
    await demoLatency();
    return _members.save(me.copyWith(methods: {...me.methods, SignInMethod.password}));
  }

  // ── Sign-in methods ──

  @override
  Future<Member> connect(SignInMethod method) async {
    await demoLatency(700);
    final me = _me();
    return _members.save(me.copyWith(methods: {...me.methods, method}));
  }

  @override
  Future<Member> disconnect(SignInMethod method) async {
    final me = _me();
    if (!me.canRemove(method)) throw const Invalid("That's your only way to sign in. Add another first.");
    await demoLatency();
    return _members.save(me.copyWith(methods: {...me.methods}..remove(method)));
  }

  // ── Devices ──

  @override
  Future<List<DeviceSession>> sessions() async {
    _me();
    await demoLatency();
    final now = DateTime.now();
    return [
      DeviceSession(id: 's_this', name: 'This iPhone', kind: DeviceKind.phone, lastActive: now, place: 'Kampala, Uganda', current: true),
      DeviceSession(id: 's_web', name: 'Chrome on Windows', kind: DeviceKind.browser, lastActive: now.subtract(const Duration(hours: 5)), place: 'Kampala, Uganda'),
      DeviceSession(id: 's_tab', name: 'Samsung Galaxy Tab', kind: DeviceKind.tablet, lastActive: now.subtract(const Duration(days: 3)), place: 'Entebbe, Uganda'),
    ].where((s) => !_signedOut.contains(s.id)).toList();
  }

  @override
  Future<void> signOutSession(String id) async {
    await demoLatency();
    _signedOut.add(id);
  }

  @override
  Future<void> signOutEverywhere() async {
    _me();
    await demoLatency();
  }

  // ── Notifications (demo: on this phone) ──

  static const _nKey = 'a360.demo.notifications';

  @override
  Future<NotificationPrefs> notificationPrefs() async {
    final list = (await SharedPreferences.getInstance()).getStringList(_nKey);
    return list == null ? const NotificationPrefs() : NotificationPrefs(newReleases: list.contains('newReleases'), reminders: list.contains('reminders'));
  }

  @override
  Future<void> saveNotificationPrefs(NotificationPrefs prefs) async => (await SharedPreferences.getInstance())
      .setStringList(_nKey, [if (prefs.newReleases) 'newReleases', if (prefs.reminders) 'reminders']);

  // ── Help and privacy ──

  @override
  Future<void> reportProblem(String message, {required String diagnostics}) async {
    if (message.trim().length < 10) throw const Invalid('Tell us a little more (10 characters or so).');
    await demoLatency(600);
  }

  @override
  Future<void> deleteAccount({String? password}) async {
    if (_me().hasPassword) _checkPassword(password);
    await demoLatency(800);
    await _members.clear();
  }

  // ── This phone ──

  @override
  Future<PlaybackPrefs> playbackPrefs() => _prefs.read();

  @override
  Future<void> savePlaybackPrefs(PlaybackPrefs prefs) => _prefs.write(prefs);
}
