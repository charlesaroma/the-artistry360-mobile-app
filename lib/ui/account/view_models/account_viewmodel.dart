// ─── Account View Model ───────────────────────────────────────────
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/data/repositories/account/account_repository.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';

part 'account_viewmodel.g.dart';

/// Account actions that change who is signed in or how they appear.
@riverpod
class AccountActions extends _$AccountActions {
  AccountRepository get _repo => ref.read(accountRepositoryProvider);

  @override
  void build() {}

  Future<void> updateName(String name) async => ref.read(sessionProvider.notifier).replace(await _repo.updateName(name));

  Future<void> requestEmailChange({required String newEmail, required String password}) =>
      _repo.requestEmailChange(newEmail: newEmail, password: password);

  Future<void> changePassword({required String current, required String next}) => _repo.changePassword(current: current, next: next);

  /// Every device, this one included.
  Future<void> signOutEverywhere() async {
    await _repo.signOutEverywhere();
    await ref.read(sessionProvider.notifier).signOut();
  }

  Future<void> deleteAccount() async {
    await _repo.deleteAccount();
    await ref.read(sessionProvider.notifier).signOut();
  }
}
