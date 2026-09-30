// ─── Member ───────────────────────────────────────────────────────
// The signed-in member, how they sign in, and what they can watch. Pure Dart.

/// Ways a member can sign in.
enum SignInMethod { password, google, apple, phone }

class Member {
  const Member({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.methods = const {SignInMethod.password},
    this.subscription,
    this.purchases = const [],
  });

  final String id;
  final String name;

  /// Empty for a member who joined with a phone number only.
  final String email;

  /// +256… once added and confirmed.
  final String? phone;
  final Set<SignInMethod> methods;
  final Subscription? subscription;

  /// Ids of films rented (pay-per-view), in the app or on the web.
  final List<String> purchases;

  bool get isSubscribed => subscription?.isActive ?? false;
  bool get hasPassword => methods.contains(SignInMethod.password);

  /// A way in can't be removed if it's the last one.
  bool canRemove(SignInMethod m) => methods.contains(m) && methods.length > 1;

  Member copyWith({String? name, String? email, String? phone, Set<SignInMethod>? methods, Subscription? subscription, List<String>? purchases}) => Member(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        methods: methods ?? this.methods,
        subscription: subscription ?? this.subscription,
        purchases: purchases ?? this.purchases,
      );
}

/// Where a plan was bought, which decides how it's cancelled: the stores'
/// plans only in the store, website plans right in the app.
enum BillingSource { appStore, googlePlay, web }

class Subscription {
  const Subscription({required this.planId, required this.status, required this.renewsAt, this.cancelAtPeriodEnd = false, this.source = BillingSource.web});

  final String planId;
  final BillingSource source;

  /// `active`, `past_due` or `cancelled`.
  final String status;
  final DateTime renewsAt;
  final bool cancelAtPeriodEnd;

  bool get isActive => status == 'active';

  Subscription copyWith({String? status, bool? cancelAtPeriodEnd}) => Subscription(
        planId: planId,
        status: status ?? this.status,
        renewsAt: renewsAt,
        cancelAtPeriodEnd: cancelAtPeriodEnd ?? this.cancelAtPeriodEnd,
        source: source,
      );
}
