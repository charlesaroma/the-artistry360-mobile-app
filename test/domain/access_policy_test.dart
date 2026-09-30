import 'package:artistry360_stream/features/auth/domain/member.dart';
import 'package:artistry360_stream/features/catalogue/domain/access_policy.dart';
import 'package:artistry360_stream/features/catalogue/domain/film.dart';
import 'package:flutter_test/flutter_test.dart';

Film film(AccessTier tier, {String id = 'ttl_1'}) => Film(id: id, title: 'T', type: 'film', synopsis: '', poster: '', access: tier);

const guest = null;
const free = Member(id: 'm', name: 'N', email: 'n@x.ug');
final subscriber = Member(
  id: 'm',
  name: 'N',
  email: 'n@x.ug',
  subscription: Subscription(planId: 'plan_monthly', status: 'active', renewsAt: DateTime(2026, 11, 1)),
);
final lapsed = Member(
  id: 'm',
  name: 'N',
  email: 'n@x.ug',
  subscription: Subscription(planId: 'plan_monthly', status: 'past_due', renewsAt: DateTime(2026, 9, 1)),
);
const buyer = Member(id: 'm', name: 'N', email: 'n@x.ug', purchases: ['ttl_ppv']);

void main() {
  test('nobody signed out can watch anything', () {
    for (final tier in AccessTier.values) {
      expect(canWatch(film(tier), guest), isFalse, reason: '$tier');
    }
  });

  test('free titles: any signed-in member', () {
    expect(canWatch(film(AccessTier.free), free), isTrue);
  });

  test('subscription titles: an active plan only', () {
    expect(canWatch(film(AccessTier.subscription), subscriber), isTrue);
    expect(canWatch(film(AccessTier.subscription), free), isFalse);
    expect(canWatch(film(AccessTier.subscription), lapsed), isFalse);
  });

  test('pay-per-view: only the film that was bought, even for subscribers', () {
    expect(canWatch(film(AccessTier.payPerView, id: 'ttl_ppv'), buyer), isTrue);
    expect(canWatch(film(AccessTier.payPerView, id: 'ttl_other'), buyer), isFalse);
    expect(canWatch(film(AccessTier.payPerView, id: 'ttl_ppv'), subscriber), isFalse);
  });
}
