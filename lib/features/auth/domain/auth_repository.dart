import 'member.dart';

/// Signing in and out (a port: implemented in `data/`, bound in `app/di.dart`).
/// Failures are domain `Failure`s (core/errors).
abstract interface class AuthRepository {
  /// The member from a saved session, or null (none, or it expired).
  Future<Member?> restore();
  Future<Member> signIn({required String email, required String password});
  Future<void> signOut();
}
