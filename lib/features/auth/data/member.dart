import 'package:json_annotation/json_annotation.dart';

part 'member.g.dart';

/// The signed-in member, as `GET auth/me` returns them: who they are and what
/// they can watch. Plans and films are bought on the web (reader app); this is
/// where the app learns about them.
@JsonSerializable()
class Member {
  const Member({required this.id, required this.name, required this.email, this.subscription, this.purchases = const []});

  final String id;
  final String name;
  final String email;
  final Subscription? subscription;

  /// Ids of pay-per-view films bought on the web.
  final List<String> purchases;

  bool get isSubscribed => subscription?.status == 'active';

  factory Member.fromJson(Map<String, dynamic> json) => _$MemberFromJson(json);
  Map<String, dynamic> toJson() => _$MemberToJson(this);
}

@JsonSerializable()
class Subscription {
  const Subscription({required this.planId, required this.status, required this.renewsAt, this.cancelAtPeriodEnd = false});

  final String planId;

  /// `active`, `past_due` or `cancelled`.
  final String status;
  final DateTime renewsAt;
  final bool cancelAtPeriodEnd;

  factory Subscription.fromJson(Map<String, dynamic> json) => _$SubscriptionFromJson(json);
  Map<String, dynamic> toJson() => _$SubscriptionToJson(this);
}
