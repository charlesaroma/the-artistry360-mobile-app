// ─── Payments Repository (demo) ───────────────────────────────────
import 'package:artistry360_stream/data/model/payments_catalog_api_model.dart';
import 'package:artistry360_stream/data/repositories/payments/payments_repository.dart';
import 'package:artistry360_stream/data/services/demo_assets.dart';
import 'package:artistry360_stream/data/services/demo_member_store.dart';
import 'package:artistry360_stream/domain/models/account.dart';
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

  /// A plausible history for the demo member: their plan's last payments
  /// and each rental.
  @override
  Future<List<PaymentRecord>> history() async {
    final me = _me();
    await demoLatency();
    final now = DateTime.now();
    final plan = me.subscription;
    return [
      if (plan != null)
        for (var i = 0; i < 3; i++)
          PaymentRecord(
            id: 'pay_plan_$i',
            date: DateTime(now.year, now.month - i, 7),
            description: '${_planName(plan.planId)} plan',
            amountLabel: formatUGX(_planPrice(plan.planId)),
            method: switch (plan.source) {
              BillingSource.appStore => 'App Store',
              BillingSource.googlePlay => 'Google Play',
              BillingSource.web => 'MTN MoMo (PesaPal)',
            },
          ),
      for (final (i, id) in me.purchases.indexed)
        PaymentRecord(id: 'pay_rent_$i', date: now.subtract(Duration(days: 4 + i * 9)), description: 'Film rental ($id)', amountLabel: formatUGX(15000), method: 'App Store'),
    ]..sort((a, b) => b.date.compareTo(a.date));
  }

  static String _planName(String id) => switch (id) {
        'plan_yearly' => 'Yearly',
        'plan_quarterly' => '3 Months',
        _ => 'Monthly',
      };

  static int _planPrice(String id) => switch (id) {
        'plan_yearly' => 200000,
        'plan_quarterly' => 55000,
        _ => 20000,
      };

  @override
  Future<Member> cancelSubscription() => _setCancelled(true);

  @override
  Future<Member> resumeSubscription() => _setCancelled(false);

  Future<Member> _setCancelled(bool cancelled) async {
    final me = _me();
    final sub = me.subscription;
    if (sub == null) throw const NotFound("You don't have a plan.");
    if (sub.source != BillingSource.web) throw const Invalid('This plan is managed in your store subscriptions.');
    await demoLatency(700);
    return _members.save(me.copyWith(subscription: sub.copyWith(cancelAtPeriodEnd: cancelled)));
  }

  @override
  Stream<Member> get updates => const Stream.empty();
}
