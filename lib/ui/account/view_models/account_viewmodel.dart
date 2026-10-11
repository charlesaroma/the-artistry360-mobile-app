// ─── Account View Model ───────────────────────────────────────────
// Everything the Account screens do (docs/06-account.md). Actions that
// change the member hand the server's new version to the session, so every
// screen updates at once.
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/data/repositories/account/account_repository.dart';
import 'package:artistry360_stream/domain/models/account.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/live_updates_viewmodel.dart';

part 'account_viewmodel.g.dart';

@riverpod
class AccountActions extends _$AccountActions {
  AccountRepository get _repo => ref.read(accountRepositoryProvider);
  Session get _session => ref.read(sessionProvider.notifier);

  @override
  void build() {}

  Future<void> _set(Future<Member> change) async => _session.replace(await change);

  // ── Profile and sign-in ──
  Future<void> updateName(String name) => _set(_repo.updateName(name));
  Future<void> requestEmailChange({required String newEmail, required String password}) => _repo.requestEmailChange(newEmail: newEmail, password: password);
  Future<void> confirmEmailChange({required String newEmail, required String code}) => _set(_repo.confirmEmailChange(newEmail: newEmail, code: code));
  Future<void> requestPhoneChange(String phone) => _repo.requestPhoneChange(phone);
  Future<void> confirmPhoneChange({required String phone, required String code}) => _set(_repo.confirmPhoneChange(phone: phone, code: code));
  Future<void> setPassword({String? current, required String next}) => _set(_repo.setPassword(current: current, next: next));
  Future<void> connect(SignInMethod m) => _set(_repo.connect(m));
  Future<void> disconnect(SignInMethod m) => _set(_repo.disconnect(m));

  // ── Membership (website plans; store plans are managed in the store) ──
  Future<void> cancelPlan() => _set(ref.read(paymentsRepositoryProvider).cancelSubscription());
  Future<void> resumePlan() => _set(ref.read(paymentsRepositoryProvider).resumeSubscription());

  // ── Devices ──
  Future<void> signOutDevice(String id) async {
    await _repo.signOutSession(id);
    ref.invalidate(devicesProvider);
  }

  /// Every device, this one included.
  Future<void> signOutEverywhere() async {
    await _repo.signOutEverywhere();
    await _session.signOut();
  }

  // ── Help and privacy ──
  Future<void> reportProblem(String message, {required String diagnostics}) => _repo.reportProblem(message, diagnostics: diagnostics);

  Future<void> deleteAccount({String? password}) async {
    await _repo.deleteAccount(password: password);
    await _session.signOut();
  }
}

@riverpod
Future<List<DeviceSession>> devices(Ref ref) {
  ref.watch(liveRevisionProvider(LiveEntity.member));
  return ref.watch(accountRepositoryProvider).sessions();
}

@riverpod
Future<List<PaymentRecord>> paymentHistory(Ref ref) {
  ref.watch(liveRevisionProvider(LiveEntity.member));
  return ref.watch(paymentsRepositoryProvider).history();
}

@riverpod
Future<List<FaqItem>> faq(Ref ref) {
  ref.watch(liveRevisionProvider(LiveEntity.faq));
  return ref.watch(contentRepositoryProvider).faq();
}

@riverpod
Future<String> appVersion(Ref ref) => ref.watch(deviceServiceProvider).appVersion();

/// Push notification choices, saved as they change.
@riverpod
class NotificationSettings extends _$NotificationSettings {
  @override
  Future<NotificationPrefs> build() => ref.watch(accountRepositoryProvider).notificationPrefs();

  Future<void> set(NotificationPrefs Function(NotificationPrefs) change) async {
    final before = state.value ?? const NotificationPrefs();
    final next = change(before);
    state = AsyncData(next);
    try {
      await ref.read(accountRepositoryProvider).saveNotificationPrefs(next);
    } catch (_) {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }
}
