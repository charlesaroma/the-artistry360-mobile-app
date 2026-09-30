// ─── Payments Repository (demo) ───────────────────────────────────
import 'package:artistry360_stream/data/model/payments_catalog_api_model.dart';
import 'package:artistry360_stream/data/repositories/payments/payments_repository.dart';
import 'package:artistry360_stream/data/services/demo_assets.dart';
import 'package:artistry360_stream/data/services/demo_member_store.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/domain/models/store_catalog.dart';
import 'package:artistry360_stream/utils/money.dart';

/// Demo purchases: the catalog from assets/demo/payments_catalog.json at the
/// Studio's prices, and every purchase succeeds after a short pause, updating
/// the demo member the way the server would. No store, no money.
class PaymentsRepositoryLocal implements PaymentsRepository {
  PaymentsRepositoryLocal(this._members);
  final DemoMemberStore _members;

  Member _me() => _members.current ?? (throw const Unauthorized());

  @override
  Future<StoreCatalog> catalog() async {
    final json = await loadDemoJson('payments_catalog') as Map<String, dynamic>;
    return CatalogApiModel.fromJson(json).toEntity(apple: true, price: (_, ugx) => formatUGX(ugx));
  }

  @override
  Future<Member> subscribe(Plan plan) async {
    final me = _me();
    await demoLatency(1200);
    final days = switch (plan.interval) {
      PlanInterval.month => 30,
      PlanInterval.quarter => 91,
      PlanInterval.year => 365,
    };
    return _members.save(Member(
      id: me.id,
      name: me.name,
      email: me.email,
      purchases: me.purchases,
      subscription: Subscription(planId: plan.id, status: 'active', renewsAt: DateTime.now().add(Duration(days: days))),
    ));
  }

  @override
  Future<Member> rent(FilmOffer film) async {
    final me = _me();
    await demoLatency(1200);
    return _members.save(Member(
      id: me.id,
      name: me.name,
      email: me.email,
      subscription: me.subscription,
      purchases: {...me.purchases, film.titleId}.toList(),
    ));
  }

  @override
  Future<void> restore() => demoLatency(600);

  @override
  Stream<Member> get updates => const Stream.empty();
}
