// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceSessionApiModel _$DeviceSessionApiModelFromJson(
  Map<String, dynamic> json,
) => DeviceSessionApiModel(
  id: json['id'] as String,
  name: json['name'] as String,
  kind: json['kind'] as String,
  lastActive: DateTime.parse(json['lastActive'] as String),
  place: json['place'] as String? ?? '',
  current: json['current'] as bool? ?? false,
);

PaymentRecordApiModel _$PaymentRecordApiModelFromJson(
  Map<String, dynamic> json,
) => PaymentRecordApiModel(
  id: json['id'] as String,
  date: DateTime.parse(json['date'] as String),
  description: json['description'] as String,
  amountLabel: json['amountLabel'] as String,
  method: json['method'] as String,
  refunded: json['refunded'] as bool? ?? false,
);

NotificationPrefsApiModel _$NotificationPrefsApiModelFromJson(
  Map<String, dynamic> json,
) => NotificationPrefsApiModel(
  newReleases: json['newReleases'] as bool? ?? true,
  reminders: json['reminders'] as bool? ?? true,
);

Map<String, dynamic> _$NotificationPrefsApiModelToJson(
  NotificationPrefsApiModel instance,
) => <String, dynamic>{
  'newReleases': instance.newReleases,
  'reminders': instance.reminders,
};

FaqApiModel _$FaqApiModelFromJson(Map<String, dynamic> json) => FaqApiModel(
  question: json['question'] as String,
  answer: json['answer'] as String,
);
