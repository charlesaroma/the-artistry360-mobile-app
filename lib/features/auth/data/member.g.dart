// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Member _$MemberFromJson(Map<String, dynamic> json) => Member(
  id: json['id'] as String,
  name: json['name'] as String,
  email: json['email'] as String,
  subscription: json['subscription'] == null
      ? null
      : Subscription.fromJson(json['subscription'] as Map<String, dynamic>),
  purchases:
      (json['purchases'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
);

Map<String, dynamic> _$MemberToJson(Member instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'email': instance.email,
  'subscription': instance.subscription,
  'purchases': instance.purchases,
};

Subscription _$SubscriptionFromJson(Map<String, dynamic> json) => Subscription(
  planId: json['planId'] as String,
  status: json['status'] as String,
  renewsAt: DateTime.parse(json['renewsAt'] as String),
  cancelAtPeriodEnd: json['cancelAtPeriodEnd'] as bool? ?? false,
);

Map<String, dynamic> _$SubscriptionToJson(Subscription instance) =>
    <String, dynamic>{
      'planId': instance.planId,
      'status': instance.status,
      'renewsAt': instance.renewsAt.toIso8601String(),
      'cancelAtPeriodEnd': instance.cancelAtPeriodEnd,
    };
