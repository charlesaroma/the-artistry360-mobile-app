// ─── Fake Auth ────────────────────────────────────────────────────
import 'package:artistry360_stream/data/repositories/auth/auth_repository.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/member.dart';

/// Sign-in kept in memory, so tests never touch the device's secure storage.
/// The one right password is `correct-horse`.
class FakeAuth implements AuthRepository {
  Member? member;

  Member _enter(String email) => member = Member(id: 'm1', name: 'Nakato', email: email);

  @override
  Future<Member?> restore() async => member;

  @override
  Future<Member> signIn({required String email, required String password}) async {
    if (password != 'correct-horse') throw const Invalid("That email and password don't match.");
    return _enter(email);
  }

  @override
  Future<Member> signUp({required String name, required String email, required String password}) async => _enter(email);

  @override
  Future<Member> signInWithGoogle() async => _enter('nakato@gmail.com');

  @override
  Future<Member> signInWithApple() async => _enter('nakato@privaterelay.appleid.com');

  @override
  Future<void> requestOtp(String phone) async {}

  @override
  Future<Member> verifyOtp({required String phone, required String code}) async => _enter('');

  @override
  Future<void> requestPasswordReset(String email) async {}

  @override
  Future<void> signOut() async => member = null;
}
