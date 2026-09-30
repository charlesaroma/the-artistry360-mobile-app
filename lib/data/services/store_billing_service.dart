// ─── Store Billing Service ────────────────────────────────────────
import 'dart:io' show Platform;

import 'package:in_app_purchase/in_app_purchase.dart';

/// Apple's and Google's billing through `in_app_purchase` (StoreKit 2,
/// Play Billing). Holds no state: the payments repository listens to
/// [updates] and decides what each purchase means.
class StoreBillingService {
  StoreBillingService([InAppPurchase? iap]) : _iap = iap ?? InAppPurchase.instance;
  final InAppPurchase _iap;

  /// The App Store on iPhone and iPad; Google Play elsewhere.
  bool get isApple => Platform.isIOS || Platform.isMacOS;

  Future<bool> available() => _iap.isAvailable();

  /// Localised products (price in the buyer's currency) by id.
  Future<Map<String, ProductDetails>> products(Set<String> ids) async {
    if (ids.isEmpty) return const {};
    final res = await _iap.queryProductDetails(ids);
    return {for (final p in res.productDetails) p.id: p};
  }

  /// Every purchase update: new, pending, restored, failed or cancelled.
  Stream<List<PurchaseDetails>> get updates => _iap.purchaseStream;

  /// Starts the store's own purchase sheet. Subscriptions are bought as
  /// non-consumables; film rentals as consumables, so the same price-point
  /// product can rent many films. [accountToken] ties the purchase to the
  /// member (an opaque id from the server, never an email).
  Future<void> buy(ProductDetails product, {required bool consumable, String? accountToken}) {
    final param = PurchaseParam(productDetails: product, applicationUserName: accountToken);
    return consumable ? _iap.buyConsumable(purchaseParam: param) : _iap.buyNonConsumable(purchaseParam: param);
  }

  /// Tells the store we've delivered it. Only after the server has granted
  /// access, so a failed check is retried on the next launch.
  Future<void> complete(PurchaseDetails p) async {
    if (p.pendingCompletePurchase) await _iap.completePurchase(p);
  }

  Future<void> restore({String? accountToken}) => _iap.restorePurchases(applicationUserName: accountToken);
}
