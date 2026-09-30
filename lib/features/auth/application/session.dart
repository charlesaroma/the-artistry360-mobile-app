import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/api/api_client.dart';
import '../data/auth_repository.dart';
import '../data/member.dart';

part 'session.g.dart';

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

  Future<void> signIn({required String email, required String password}) async {
    final member = await ref.read(authRepositoryProvider).signIn(email: email, password: password);
    state = AsyncData(member);
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AsyncData(null);
  }
}
