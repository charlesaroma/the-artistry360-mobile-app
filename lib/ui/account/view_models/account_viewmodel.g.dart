// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AccountActions)
final accountActionsProvider = AccountActionsProvider._();

final class AccountActionsProvider
    extends $NotifierProvider<AccountActions, void> {
  AccountActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountActionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountActionsHash();

  @$internal
  @override
  AccountActions create() => AccountActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$accountActionsHash() => r'5d329f82c35cb45c8a35517c5e0a31b399eca1e3';

abstract class _$AccountActions extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(devices)
final devicesProvider = DevicesProvider._();

final class DevicesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DeviceSession>>,
          List<DeviceSession>,
          FutureOr<List<DeviceSession>>
        >
    with
        $FutureModifier<List<DeviceSession>>,
        $FutureProvider<List<DeviceSession>> {
  DevicesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'devicesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$devicesHash();

  @$internal
  @override
  $FutureProviderElement<List<DeviceSession>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<DeviceSession>> create(Ref ref) {
    return devices(ref);
  }
}

String _$devicesHash() => r'fcfef5d5e2166db48b023a5a7b2e30c4eb8c0c8d';

@ProviderFor(paymentHistory)
final paymentHistoryProvider = PaymentHistoryProvider._();

final class PaymentHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PaymentRecord>>,
          List<PaymentRecord>,
          FutureOr<List<PaymentRecord>>
        >
    with
        $FutureModifier<List<PaymentRecord>>,
        $FutureProvider<List<PaymentRecord>> {
  PaymentHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'paymentHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$paymentHistoryHash();

  @$internal
  @override
  $FutureProviderElement<List<PaymentRecord>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PaymentRecord>> create(Ref ref) {
    return paymentHistory(ref);
  }
}

String _$paymentHistoryHash() => r'ea155395e22c6b7bf9c173fee43432ead6d478bb';

@ProviderFor(faq)
final faqProvider = FaqProvider._();

final class FaqProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FaqItem>>,
          List<FaqItem>,
          FutureOr<List<FaqItem>>
        >
    with $FutureModifier<List<FaqItem>>, $FutureProvider<List<FaqItem>> {
  FaqProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'faqProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$faqHash();

  @$internal
  @override
  $FutureProviderElement<List<FaqItem>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<FaqItem>> create(Ref ref) {
    return faq(ref);
  }
}

String _$faqHash() => r'07f6b1895af68901b4de435604890c449ffc0e57';

@ProviderFor(appVersion)
final appVersionProvider = AppVersionProvider._();

final class AppVersionProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  AppVersionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appVersionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appVersionHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return appVersion(ref);
  }
}

String _$appVersionHash() => r'09cca8f05214c8c51dc76b9895fc9a3c0ab0467f';

/// Push notification choices, saved as they change.

@ProviderFor(NotificationSettings)
final notificationSettingsProvider = NotificationSettingsProvider._();

/// Push notification choices, saved as they change.
final class NotificationSettingsProvider
    extends $AsyncNotifierProvider<NotificationSettings, NotificationPrefs> {
  /// Push notification choices, saved as they change.
  NotificationSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationSettingsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationSettingsHash();

  @$internal
  @override
  NotificationSettings create() => NotificationSettings();
}

String _$notificationSettingsHash() =>
    r'67c50763723714bff215c152dc4ef7e55ae48f8d';

/// Push notification choices, saved as they change.

abstract class _$NotificationSettings
    extends $AsyncNotifier<NotificationPrefs> {
  FutureOr<NotificationPrefs> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<NotificationPrefs>, NotificationPrefs>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NotificationPrefs>, NotificationPrefs>,
              AsyncValue<NotificationPrefs>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
