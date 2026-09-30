import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/data/repositories/payments/payments_repository_local.dart';
import 'package:artistry360_stream/data/services/demo_member_store.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/member.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('signed out cannot buy', () async {
    final repo = PaymentsRepositoryLocal(DemoMemberStore());
    final plan = (await repo.catalog()).plans.first;
    expect(repo.subscribe(plan), throwsA(isA<Unauthorized>()));
  });

  test('subscribing and renting update the member, and are remembered', () async {
    final members = DemoMemberStore();
    await members.save(const Member(id: 'm1', name: 'Nakato', email: 'n@example.com'));
    final repo = PaymentsRepositoryLocal(members);
    final catalog = await repo.catalog();

    final subscribed = await repo.subscribe(catalog.plans.last);
    expect(subscribed.isSubscribed, isTrue);
    expect(subscribed.subscription!.planId, 'plan_yearly');
    expect(subscribed.subscription!.renewsAt.isAfter(DateTime.now().add(const Duration(days: 300))), isTrue);

    final rented = await repo.rent(catalog.films['ttl_012']!);
    expect(rented.purchases, contains('ttl_012'));
    expect(rented.isSubscribed, isTrue, reason: 'renting keeps the plan');
    expect((await DemoMemberStore().read())?.purchases, contains('ttl_012'), reason: 'saved across restarts');
  });
}
