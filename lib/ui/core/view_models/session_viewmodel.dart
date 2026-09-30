// ─── Session View Model ───────────────────────────────────────────
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/data/repositories/auth/auth_repository.dart';
import 'package:artistry360_stream/domain/models/member.dart';

part 'session_viewmodel.g.dart';

/// Who is signed in: the app's `MemberContext`.
///
/// Every provider holding a member's own data (My List, progress, payments)
/// watches this one, so signing out or switching account resets all of it at
/// once and nothing of one account is left for the next (the websites'
/// `["member", id]` realm).
@Riverpod(keepAlive: true)
class Session extends _$Session {
  @override
  Future<Member?> build() {
    // A failed token refresh anywhere ends the session here.
    Future.microtask(() => ref.read(sessionExpiryProvider.notifier).set(() async => state = const AsyncData(null)));
    return ref.watch(authRepositoryProvider).restore();
  }

  AuthRepository get _auth => ref.read(authRepositoryProvider);

  /// Runs a sign-in and makes its member the session.
  Future<void> _enter(Future<Member> Function() signIn) async => state = AsyncData(await signIn());

  Future<void> signIn({required String email, required String password}) => _enter(() => _auth.signIn(email: email, password: password));

  Future<void> signUp({required String name, required String email, required String password}) =>
      _enter(() => _auth.signUp(name: name, email: email, password: password));

  Future<void> signInWithGoogle() => _enter(_auth.signInWithGoogle);
  Future<void> signInWithApple() => _enter(_auth.signInWithApple);
  Future<void> verifyOtp({required String phone, required String code}) => _enter(() => _auth.verifyOtp(phone: phone, code: code));

  /// After an account change (name, email): show the new details.
  void replace(Member member) => state = AsyncData(member);

  Future<void> signOut() async {
    await _auth.signOut();
    state = const AsyncData(null);
  }
}
