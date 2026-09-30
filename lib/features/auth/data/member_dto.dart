import 'package:json_annotation/json_annotation.dart';

import '../domain/member.dart';

part 'member_dto.g.dart';

/// `GET auth/me` as JSON. Only this file knows the wire format.
@JsonSerializable()
class MemberDto {
  const MemberDto({required this.id, required this.name, required this.email, this.subscription, this.purchases = const []});

  final String id;
  final String name;
  final String email;
  final SubscriptionDto? subscription;
  final List<String> purchases;

  factory MemberDto.fromJson(Map<String, dynamic> json) => _$MemberDtoFromJson(json);
  Map<String, dynamic> toJson() => _$MemberDtoToJson(this);

  factory MemberDto.fromEntity(Member m) => MemberDto(
        id: m.id,
        name: m.name,
        email: m.email,
        purchases: m.purchases,
        subscription: m.subscription == null ? null : SubscriptionDto.fromEntity(m.subscription!),
      );

  Member toEntity() => Member(id: id, name: name, email: email, purchases: purchases, subscription: subscription?.toEntity());
}

@JsonSerializable()
class SubscriptionDto {
  const SubscriptionDto({required this.planId, required this.status, required this.renewsAt, this.cancelAtPeriodEnd = false});

  final String planId;
  final String status;
  final DateTime renewsAt;
  final bool cancelAtPeriodEnd;

  factory SubscriptionDto.fromJson(Map<String, dynamic> json) => _$SubscriptionDtoFromJson(json);
  Map<String, dynamic> toJson() => _$SubscriptionDtoToJson(this);

  factory SubscriptionDto.fromEntity(Subscription s) =>
      SubscriptionDto(planId: s.planId, status: s.status, renewsAt: s.renewsAt, cancelAtPeriodEnd: s.cancelAtPeriodEnd);

  Subscription toEntity() => Subscription(planId: planId, status: status, renewsAt: renewsAt, cancelAtPeriodEnd: cancelAtPeriodEnd);
}
