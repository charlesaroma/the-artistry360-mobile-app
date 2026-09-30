// ─── Member API Model ─────────────────────────────────────────────
// `GET auth/me` as JSON:
//   { id, name, email, phone?, methods: ["password", "google"],
//     subscription?: { planId, status, renewsAt, cancelAtPeriodEnd, source: "app_store" | "google_play" | "web" },
//     purchases: ["ttl_004"] }
import 'package:json_annotation/json_annotation.dart';

import 'package:artistry360_stream/domain/models/member.dart';

part 'member_api_model.g.dart';

@JsonSerializable(includeIfNull: false)
class MemberApiModel {
  const MemberApiModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.methods = const ['password'],
    this.subscription,
    this.purchases = const [],
  });

  final String id;
  final String name;
  final String email;
  final String? phone;

  /// Ways to sign in; unknown ones are ignored.
  final List<String> methods;
  final SubscriptionApiModel? subscription;
  final List<String> purchases;

  factory MemberApiModel.fromJson(Map<String, dynamic> json) => _$MemberApiModelFromJson(json);
  Map<String, dynamic> toJson() => _$MemberApiModelToJson(this);

  factory MemberApiModel.fromEntity(Member m) => MemberApiModel(
        id: m.id,
        name: m.name,
        email: m.email,
        phone: m.phone,
        methods: [for (final x in m.methods) x.name],
        purchases: m.purchases,
        subscription: m.subscription == null ? null : SubscriptionApiModel.fromEntity(m.subscription!),
      );

  Member toEntity() => Member(
        id: id,
        name: name,
        email: email,
        phone: phone,
        methods: {for (final x in methods) ?SignInMethod.values.asNameMap()[x]},
        purchases: purchases,
        subscription: subscription?.toEntity(),
      );
}

@JsonSerializable()
class SubscriptionApiModel {
  const SubscriptionApiModel({required this.planId, required this.status, required this.renewsAt, this.cancelAtPeriodEnd = false, this.source = 'web'});

  final String planId;

  /// `app_store`, `google_play` or `web`.
  final String source;
  final String status;
  final DateTime renewsAt;
  final bool cancelAtPeriodEnd;

  factory SubscriptionApiModel.fromJson(Map<String, dynamic> json) => _$SubscriptionApiModelFromJson(json);
  Map<String, dynamic> toJson() => _$SubscriptionApiModelToJson(this);

  factory SubscriptionApiModel.fromEntity(Subscription s) =>
      SubscriptionApiModel(planId: s.planId, status: s.status, renewsAt: s.renewsAt, cancelAtPeriodEnd: s.cancelAtPeriodEnd, source: _sourceIds[s.source]!);

  static const _sourceIds = {BillingSource.appStore: 'app_store', BillingSource.googlePlay: 'google_play', BillingSource.web: 'web'};

  Subscription toEntity() => Subscription(
        planId: planId,
        status: status,
        renewsAt: renewsAt,
        cancelAtPeriodEnd: cancelAtPeriodEnd,
        source: _sourceIds.entries.where((e) => e.value == source).firstOrNull?.key ?? BillingSource.web,
      );
}
