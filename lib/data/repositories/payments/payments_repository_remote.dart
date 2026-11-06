// ─── Payments Repository (stores + API) ───────────────────────────
import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import 'package:artistry360_stream/data/model/account_api_model.dart';
import 'package:artistry360_stream/data/model/member_api_model.dart';
import 'package:artistry360_stream/data/model/payments_catalog_api_model.dart';
import 'package:artistry360_stream/data/repositories/payments/payments_repository.dart';
import 'package:artistry360_stream/data/services/api/api_client.dart';
import 'package:artistry360_stream/data/services/api/failure_mapping.dart';
import 'package:artistry360_stream/data/services/store_billing_service.dart';
import 'package:artistry360_stream/domain/models/account.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/domain/models/store_catalog.dart';
import 'package:artistry360_stream/utils/money.dart';

/// The flow for every purchase:
/// 1. `GET payments/catalog` says what's for sale and which store product
///    each item is.
/// 2. The store sheet takes the payment.
/// 3. The receipt goes to `POST payments/apple/verify` or `payments/google/verify`;
///    the server checks it with Apple or Google and grants the plan or film.
/// 4. Only then is the purchase completed with the store.
class PaymentsRepositoryRemote implements PaymentsRepository {
  PaymentsRepositoryRemote(this._api, this._store) {
    _sub = _store.updates.listen(_onUpdates, onError: (_) {});
  }

  final ApiClient _api;
  final StoreBillingService _store;
  late final StreamSubscription<List<PurchaseDetails>> _sub;
  final _updates = StreamController<Member>.broadcast();

  var _products = <String, ProductDetails>{};
  CatalogApiModel? _catalog;

  /// Purchases started here, waiting for the store's answer.
  final _waiting = <String, Completer<Member>>{};

  /// Which film a rental product was bought for.
  final _filmFor = <String, String>{};

  // ── Catalog ──

  @override
  Future<StoreCatalog> catalog() => guard(() async {
        final c = _catalog = CatalogApiModel.fromJson(await _api.get<Map<String, dynamic>>('/payments/catalog'));
        final apple = _store.isApple;
        if (await _store.available()) _products = await _store.products(c.productIds(apple: apple));
        return c.toEntity(apple: apple, price: (id, ugx) => _products[id]?.price ?? formatUGX(ugx));
      });

  // ── Buying ──

  @override
  Future<Member> subscribe(Plan plan) {
    final p = _catalog?.plans.where((x) => x.id == plan.id).firstOrNull;
    return _buy(p?.store.idFor(apple: _store.isApple), consumable: false);
  }

  @override
  Future<Member> rent(FilmOffer film) {
    final f = _catalog?.films.offers.where((x) => x.titleId == film.titleId).firstOrNull;
    // The product for the price stage right now (early access, premiere or standard).
    final id = f?.offerAt(DateTime.now())?.store.idFor(apple: _store.isApple);
    if (id != null) _filmFor[id] = film.titleId;
    return _buy(id, consumable: true);
  }

  Future<Member> _buy(String? productId, {required bool consumable}) async {
    if (!await _store.available()) throw const Unknown("Purchases aren't available on this device right now.");
    final product = productId == null ? null : _products[productId];
    if (product == null) throw const NotFound("This isn't on sale right now.");
    final done = _waiting[product.id] = Completer<Member>();
    await _store.buy(product, consumable: consumable);
    return done.future;
  }

  @override
  Future<void> restore() => _store.restore();

  @override
  Future<List<PaymentRecord>> history() => guard(() async => [
        for (final j in await _api.get<List<dynamic>>('/payments/history')) PaymentRecordApiModel.fromJson(j as Map<String, dynamic>).toEntity(),
      ]);

  @override
  Future<Member> cancelSubscription() => guard(() async => MemberApiModel.fromJson(await _api.post<Map<String, dynamic>>('/payments/subscription/cancel')).toEntity());

  @override
  Future<Member> resumeSubscription() => guard(() async => MemberApiModel.fromJson(await _api.post<Map<String, dynamic>>('/payments/subscription/resume')).toEntity());

  @override
  Stream<Member> get updates => _updates.stream;

  // ── Store answers ──

  Future<void> _onUpdates(List<PurchaseDetails> list) async {
    for (final p in list) {
      final waiting = _waiting.remove(p.productID);
      switch (p.status) {
        case PurchaseStatus.pending:
          if (waiting != null) _waiting[p.productID] = waiting; // still waiting (e.g. Ask to Buy)
        case PurchaseStatus.canceled:
          await _store.complete(p);
          waiting?.completeError(const Cancelled());
        case PurchaseStatus.error:
          await _store.complete(p);
          waiting?.completeError(Unknown(p.error?.message ?? 'The store couldn’t take the payment.'));
        case PurchaseStatus.purchased || PurchaseStatus.restored:
          try {
            final member = await _verify(p);
            await _store.complete(p);
            waiting == null ? _updates.add(member) : waiting.complete(member);
          } on Failure catch (e) {
            // Not completed: the store offers it again next launch.
            waiting?.completeError(e);
          }
      }
    }
  }

  Future<Member> _verify(PurchaseDetails p) => guard(() async {
        final titleId = _filmFor.remove(p.productID);
        final apple = _store.isApple;
        final json = await _api.post<Map<String, dynamic>>(apple ? '/payments/apple/verify' : '/payments/google/verify', body: {
          'productId': p.productID,
          if (apple) 'transactionId': p.purchaseID,
          apple ? 'receipt' : 'purchaseToken': p.verificationData.serverVerificationData,
          'titleId': ?titleId,
        });
        return MemberApiModel.fromJson(json).toEntity();
      });

  void dispose() {
    _sub.cancel();
    _updates.close();
  }
}
