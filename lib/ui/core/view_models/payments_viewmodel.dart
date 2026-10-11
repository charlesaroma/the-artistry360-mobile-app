// ─── Payments View Model ──────────────────────────────────────────
// Buying in the app: the catalog, and a checkout that updates who's signed
// in once the server has confirmed the purchase. Shared by the paywall on a
// title, the Plans screen and Account.
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/domain/models/store_catalog.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';
import 'package:artistry360_stream/utils/cache_for.dart';
import 'package:artistry360_stream/ui/core/view_models/live_updates_viewmodel.dart';

part 'payments_viewmodel.g.dart';

/// Plans and film rentals with the store's prices, kept 30 minutes.
@riverpod
Future<StoreCatalog> storeCatalog(Ref ref) {
  ref.cacheFor(const Duration(minutes: 30));
  ref.watch(liveRevisionProvider(LiveEntity.plans));
  return ref.watch(paymentsRepositoryProvider).catalog();
}

/// Purchases confirmed later (renewals, restores, Ask to Buy). `app.dart`
/// listens and updates the session.
@Riverpod(keepAlive: true)
Stream<Member> purchaseUpdates(Ref ref) => ref.watch(paymentsRepositoryProvider).updates;

/// How a purchase ended.
enum CheckoutResult { done, cancelled }

/// The item being bought right now (a plan id or a title id), or null.
@riverpod
class Checkout extends _$Checkout {
  @override
  String? build() => null;

  Future<CheckoutResult> subscribe(Plan plan) => _run(plan.id, () => ref.read(paymentsRepositoryProvider).subscribe(plan));
  Future<CheckoutResult> rent(FilmOffer film) => _run(film.titleId, () => ref.read(paymentsRepositoryProvider).rent(film));

  Future<void> restore() => ref.read(paymentsRepositoryProvider).restore();

  /// Runs one purchase at a time. Throws a `Failure` for real problems.
  Future<CheckoutResult> _run(String id, Future<Member> Function() buy) async {
    if (state != null) return CheckoutResult.cancelled;
    state = id;
    try {
      ref.read(sessionProvider.notifier).replace(await buy());
      return CheckoutResult.done;
    } on Cancelled {
      return CheckoutResult.cancelled;
    } finally {
      if (ref.mounted) state = null;
    }
  }
}
