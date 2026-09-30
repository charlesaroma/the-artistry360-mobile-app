// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Account actions that change who is signed in or how they appear.

@ProviderFor(AccountActions)
final accountActionsProvider = AccountActionsProvider._();

/// Account actions that change who is signed in or how they appear.
final class AccountActionsProvider
    extends $NotifierProvider<AccountActions, void> {
  /// Account actions that change who is signed in or how they appear.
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

String _$accountActionsHash() => r'0baa62a4a1e926a52ea31f4ef908dbb781507362';

/// Account actions that change who is signed in or how they appear.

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
