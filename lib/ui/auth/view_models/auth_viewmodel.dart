// ─── Auth View Model ──────────────────────────────────────────────
// The sign-in steps that don't sign anyone in yet: texting a code and
// emailing a reset link. Signing in itself goes through the session.
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';

part 'auth_viewmodel.g.dart';

@riverpod
class AuthSteps extends _$AuthSteps {
  @override
  void build() {}

  /// Texts a 6-digit code to [phone] (already in +256 form).
  Future<void> requestOtp(String phone) => ref.read(authRepositoryProvider).requestOtp(phone);

  /// Emails a reset link. Always "sent", so it never reveals an account.
  Future<void> requestPasswordReset(String email) => ref.read(authRepositoryProvider).requestPasswordReset(email);
}
