// ─── Auth Port ────────────────────────────────────────────────────
import 'package:artistry360_stream/domain/models/member.dart';

/// Signing in and out (a port: implemented in `data/`, bound in config/dependencies.dart).
/// Failures are domain `Failure`s (core/errors). Every sign-in returns the
/// member and leaves the tokens saved by the data layer.
abstract interface class AuthRepository {
  /// The member from a saved session, or null (none, or it expired).
  Future<Member?> restore();

  Future<Member> signIn({required String email, required String password});
  Future<Member> signUp({required String name, required String email, required String password});

  /// Runs the platform's Google / Apple sheet, then `POST auth/google|apple`.
  Future<Member> signInWithGoogle();
  Future<Member> signInWithApple();

  /// Texts a 6-digit code to [phone] (+256…).
  Future<void> requestOtp(String phone);
  Future<Member> verifyOtp({required String phone, required String code});

  /// Emails a reset link. Always "succeeds", so it never reveals whether an
  /// email has an account.
  Future<void> requestPasswordReset(String email);

  Future<void> signOut();
}
