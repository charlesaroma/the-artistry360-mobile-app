import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:artistry360_stream/data/repositories/account/account_repository_local.dart';
import 'package:artistry360_stream/data/repositories/payments/payments_repository_local.dart';
import 'package:artistry360_stream/data/services/demo_member_store.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/member.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DemoMemberStore members;
  late AccountRepositoryLocal account;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    members = DemoMemberStore();
    await members.save(const Member(id: 'm1', name: 'Nakato', email: 'n@example.com'));
    account = AccountRepositoryLocal(members);
  });

  test('changing email needs the password, then the code', () async {
    expect(account.requestEmailChange(newEmail: 'new@example.com', password: 'short'), throwsA(isA<Invalid>()));
    await account.requestEmailChange(newEmail: 'new@example.com', password: 'right-password');
    expect(account.confirmEmailChange(newEmail: 'new@example.com', code: '000000'), throwsA(isA<Invalid>()));
    final m = await account.confirmEmailChange(newEmail: 'new@example.com', code: AccountRepositoryLocal.code);
    expect(m.email, 'new@example.com');
  });

  test('a phone number is confirmed by code and becomes a way to sign in', () async {
    await account.requestPhoneChange('0772 123 456');
    final m = await account.confirmPhoneChange(phone: '0772 123 456', code: AccountRepositoryLocal.code);
    expect(m.phone, '+256772123456');
    expect(m.methods, contains(SignInMethod.phone));
  });

  test('the last way to sign in cannot be removed', () async {
    expect(account.disconnect(SignInMethod.password), throwsA(isA<Invalid>()));
    await account.connect(SignInMethod.google);
    final m = await account.disconnect(SignInMethod.password);
    expect(m.methods, {SignInMethod.google});
    expect(m.hasPassword, isFalse);
  });

  test('store plans are managed in the store; website plans cancel and resume here', () async {
    final payments = PaymentsRepositoryLocal(members);
    final plan = (await payments.catalog()).plans.first;
    await payments.subscribe(plan); // demo plans are recorded as website plans
    final cancelled = await payments.cancelSubscription();
    expect(cancelled.subscription!.cancelAtPeriodEnd, isTrue);
    expect(cancelled.isSubscribed, isTrue, reason: 'access runs to the end of the period');
    expect((await payments.resumeSubscription()).subscription!.cancelAtPeriodEnd, isFalse);

    await members.save(members.current!.copyWith(
      subscription: Subscription(planId: 'plan_monthly', status: 'active', renewsAt: DateTime(2099), source: BillingSource.appStore),
    ));
    expect(payments.cancelSubscription(), throwsA(isA<Invalid>()));
  });

  test('deleting needs the password and signs the member out', () async {
    expect(account.deleteAccount(password: 'nope'), throwsA(isA<Invalid>()));
    await account.deleteAccount(password: 'right-password');
    expect(members.current, isNull);
    expect(await DemoMemberStore().read(), isNull);
  });
}
