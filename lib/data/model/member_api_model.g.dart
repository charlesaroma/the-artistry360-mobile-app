// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MemberApiModel _$MemberApiModelFromJson(
  Map<String, dynamic> json,
) => MemberApiModel(
  id: json['id'] as String,
  name: json['name'] as String,
  email: json['email'] as String,
  phone: json['phone'] as String?,
  methods:
      (json['methods'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const ['password'],
  subscription: json['subscription'] == null
      ? null
      : SubscriptionApiModel.fromJson(
          json['subscription'] as Map<String, dynamic>,
        ),
  purchases:
      (json['purchases'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
);

Map<String, dynamic> _$MemberApiModelToJson(MemberApiModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'phone': ?instance.phone,
      'methods': instance.methods,
      'subscription': ?instance.subscription,
      'purchases': instance.purchases,
    };

SubscriptionApiModel _$SubscriptionApiModelFromJson(
  Map<String, dynamic> json,
) => SubscriptionApiModel(
  planId: json['planId'] as String,
  status: json['status'] as String,
  renewsAt: DateTime.parse(json['renewsAt'] as String),
  cancelAtPeriodEnd: json['cancelAtPeriodEnd'] as bool? ?? false,
  source: json['source'] as String? ?? 'web',
);

Map<String, dynamic> _$SubscriptionApiModelToJson(
  SubscriptionApiModel instance,
) => <String, dynamic>{
  'planId': instance.planId,
  'source': instance.source,
  'status': instance.status,
  'renewsAt': instance.renewsAt.toIso8601String(),
  'cancelAtPeriodEnd': instance.cancelAtPeriodEnd,
};
