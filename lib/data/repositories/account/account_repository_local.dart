// ─── Account Repository (demo) ────────────────────────────────────
import 'package:artistry360_stream/data/repositories/account/account_repository.dart';
import 'package:artistry360_stream/data/services/demo_assets.dart';
import 'package:artistry360_stream/data/services/playback_prefs_store.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/domain/models/playback_prefs.dart';
import 'package:artistry360_stream/domain/use_cases/validate_input.dart';

/// Checks input like the server and pretends the rest worked.
class AccountRepositoryLocal implements AccountRepository {
  AccountRepositoryLocal(this._currentMember, [this._prefs = const PlaybackPrefsStore()]);
  final Member? Function() _currentMember;
  final PlaybackPrefsStore _prefs;

  Member _me() => _currentMember() ?? (throw const Unauthorized());

  @override
  Future<Member> updateName(String name) async {
    final me = _me();
    if (nameProblem(name) case final p?) throw Invalid(p, fieldErrors: {'name': p});
    await demoLatency();
    return Member(id: me.id, name: name.trim(), email: me.email, subscription: me.subscription, purchases: me.purchases);
  }

  @override
  Future<void> requestEmailChange({required String newEmail, required String password}) async {
    _me();
    if (emailProblem(newEmail) case final p?) throw Invalid(p, fieldErrors: {'email': p});
    if (passwordProblem(password) != null) throw const Invalid("That password isn't right.", fieldErrors: {'password': "That password isn't right."});
    await demoLatency();
  }

  @override
  Future<void> changePassword({required String current, required String next}) async {
    _me();
    if (passwordProblem(current) != null) throw const Invalid("That password isn't right.", fieldErrors: {'current': "That password isn't right."});
    if (passwordProblem(next) case final p?) throw Invalid(p, fieldErrors: {'next': p});
    await demoLatency();
  }

  @override
  Future<void> signOutEverywhere() async {
    _me();
    await demoLatency();
  }

  @override
  Future<void> deleteAccount() async {
    _me();
    await demoLatency(600);
  }

  @override
  Future<PlaybackPrefs> playbackPrefs() => _prefs.read();

  @override
  Future<void> savePlaybackPrefs(PlaybackPrefs prefs) => _prefs.write(prefs);
}
