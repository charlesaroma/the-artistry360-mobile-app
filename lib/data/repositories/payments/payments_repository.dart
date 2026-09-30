// ─── Payments Repository ──────────────────────────────────────────
import 'package:artistry360_stream/domain/models/account.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/domain/models/store_catalog.dart';

/// Buying in the app, through Apple's and Google's billing (docs/01-app-plan.md,
/// section 2). Every purchase is confirmed by our server before access is
/// given; each method returns the member as the server now sees them.
/// A member who backs out gets `Cancelled`.
abstract interface class PaymentsRepository {
  /// Plans and film rentals, with the store's prices.
  Future<StoreCatalog> catalog();

  Future<Member> subscribe(Plan plan);
  Future<Member> rent(FilmOffer film);

  /// Asks the store for past purchases (Apple requires the button). Any
  /// found arrive through [updates].
  Future<void> restore();

  /// Every payment, newest first: plan periods and rentals, from any store.
  Future<List<PaymentRecord>> history();

  /// Website plans only: the stores' plans are cancelled in the store.
  /// Access continues to the end of the paid period.
  Future<Member> cancelSubscription();
  Future<Member> resumeSubscription();

  /// Purchases confirmed outside a button press: renewals, restores, and
  /// ones a parent approved later ("Ask to Buy").
  Stream<Member> get updates;
}
