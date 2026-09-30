// ─── Account API Models ───────────────────────────────────────────
// `GET auth/sessions`, `GET payments/history`, `GET me/notification-preferences`
// and `GET content/faq`.
import 'package:json_annotation/json_annotation.dart';

import 'package:artistry360_stream/domain/models/account.dart';

part 'account_api_model.g.dart';

@JsonSerializable(createToJson: false)
class DeviceSessionApiModel {
  const DeviceSessionApiModel({required this.id, required this.name, required this.kind, required this.lastActive, this.place = '', this.current = false});
  final String id;
  final String name;

  /// `phone`, `tablet`, `browser` or `tv`.
  final String kind;
  final DateTime lastActive;
  final String place;
  final bool current;

  factory DeviceSessionApiModel.fromJson(Map<String, dynamic> json) => _$DeviceSessionApiModelFromJson(json);

  DeviceSession toEntity() => DeviceSession(
        id: id,
        name: name,
        kind: DeviceKind.values.asNameMap()[kind] ?? DeviceKind.browser,
        lastActive: lastActive,
        place: place,
        current: current,
      );
}

@JsonSerializable(createToJson: false)
class PaymentRecordApiModel {
  const PaymentRecordApiModel({required this.id, required this.date, required this.description, required this.amountLabel, required this.method, this.refunded = false});
  final String id;
  final DateTime date;
  final String description;

  /// Formatted by the server in the currency charged ("UGX 20,000", "$4.99").
  final String amountLabel;
  final String method;
  final bool refunded;

  factory PaymentRecordApiModel.fromJson(Map<String, dynamic> json) => _$PaymentRecordApiModelFromJson(json);

  PaymentRecord toEntity() => PaymentRecord(id: id, date: date, description: description, amountLabel: amountLabel, method: method, refunded: refunded);
}

@JsonSerializable()
class NotificationPrefsApiModel {
  const NotificationPrefsApiModel({this.newReleases = true, this.reminders = true});
  final bool newReleases;
  final bool reminders;

  factory NotificationPrefsApiModel.fromJson(Map<String, dynamic> json) => _$NotificationPrefsApiModelFromJson(json);
  Map<String, dynamic> toJson() => _$NotificationPrefsApiModelToJson(this);

  factory NotificationPrefsApiModel.fromEntity(NotificationPrefs p) => NotificationPrefsApiModel(newReleases: p.newReleases, reminders: p.reminders);
  NotificationPrefs toEntity() => NotificationPrefs(newReleases: newReleases, reminders: reminders);
}

@JsonSerializable(createToJson: false)
class FaqApiModel {
  const FaqApiModel({required this.question, required this.answer});
  final String question;
  final String answer;

  factory FaqApiModel.fromJson(Map<String, dynamic> json) => _$FaqApiModelFromJson(json);
  FaqItem toEntity() => FaqItem(question: question, answer: answer);
}
