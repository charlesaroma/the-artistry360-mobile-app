/// The signed-in member and what they can watch. Plans and films are bought
/// on the web (reader app); the app only reads them. Pure Dart.
class Member {
  const Member({required this.id, required this.name, required this.email, this.subscription, this.purchases = const []});

  final String id;
  final String name;
  final String email;
  final Subscription? subscription;

  /// Ids of pay-per-view films bought on the web.
  final List<String> purchases;

  bool get isSubscribed => subscription?.isActive ?? false;
}

class Subscription {
  const Subscription({required this.planId, required this.status, required this.renewsAt, this.cancelAtPeriodEnd = false});

  final String planId;

  /// `active`, `past_due` or `cancelled`.
  final String status;
  final DateTime renewsAt;
  final bool cancelAtPeriodEnd;

  bool get isActive => status == 'active';
}
