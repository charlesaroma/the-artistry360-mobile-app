import 'package:json_annotation/json_annotation.dart';

import 'package:artistry360_stream/domain/models/member.dart';

part 'member_api_model.g.dart';

/// `GET auth/me` as JSON. Only this file knows the wire format.
@JsonSerializable()
class MemberApiModel {
  const MemberApiModel({required this.id, required this.name, required this.email, this.subscription, this.purchases = const []});

  final String id;
  final String name;
  final String email;
  final SubscriptionApiModel? subscription;
  final List<String> purchases;

  factory MemberApiModel.fromJson(Map<String, dynamic> json) => _$MemberApiModelFromJson(json);
  Map<String, dynamic> toJson() => _$MemberApiModelToJson(this);

  factory MemberApiModel.fromEntity(Member m) => MemberApiModel(
        id: m.id,
        name: m.name,
        email: m.email,
        purchases: m.purchases,
        subscription: m.subscription == null ? null : SubscriptionApiModel.fromEntity(m.subscription!),
      );

  Member toEntity() => Member(id: id, name: name, email: email, purchases: purchases, subscription: subscription?.toEntity());
}

@JsonSerializable()
class SubscriptionApiModel {
  const SubscriptionApiModel({required this.planId, required this.status, required this.renewsAt, this.cancelAtPeriodEnd = false});

  final String planId;
  final String status;
  final DateTime renewsAt;
  final bool cancelAtPeriodEnd;

  factory SubscriptionApiModel.fromJson(Map<String, dynamic> json) => _$SubscriptionApiModelFromJson(json);
  Map<String, dynamic> toJson() => _$SubscriptionApiModelToJson(this);

  factory SubscriptionApiModel.fromEntity(Subscription s) =>
      SubscriptionApiModel(planId: s.planId, status: s.status, renewsAt: s.renewsAt, cancelAtPeriodEnd: s.cancelAtPeriodEnd);

  Subscription toEntity() => Subscription(planId: planId, status: status, renewsAt: renewsAt, cancelAtPeriodEnd: cancelAtPeriodEnd);
}
