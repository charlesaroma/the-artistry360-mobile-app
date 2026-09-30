// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MemberApiModel _$MemberApiModelFromJson(Map<String, dynamic> json) =>
    MemberApiModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      subscription: json['subscription'] == null
          ? null
          : SubscriptionApiModel.fromJson(
              json['subscription'] as Map<String, dynamic>,
            ),
      purchases:
          (json['purchases'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$MemberApiModelToJson(MemberApiModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'subscription': instance.subscription,
      'purchases': instance.purchases,
    };

SubscriptionApiModel _$SubscriptionApiModelFromJson(
  Map<String, dynamic> json,
) => SubscriptionApiModel(
  planId: json['planId'] as String,
  status: json['status'] as String,
  renewsAt: DateTime.parse(json['renewsAt'] as String),
  cancelAtPeriodEnd: json['cancelAtPeriodEnd'] as bool? ?? false,
);

Map<String, dynamic> _$SubscriptionApiModelToJson(
  SubscriptionApiModel instance,
) => <String, dynamic>{
  'planId': instance.planId,
  'status': instance.status,
  'renewsAt': instance.renewsAt.toIso8601String(),
  'cancelAtPeriodEnd': instance.cancelAtPeriodEnd,
};
