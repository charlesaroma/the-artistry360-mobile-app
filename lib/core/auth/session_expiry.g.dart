// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_expiry.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A hook the HTTP layer calls when a token refresh fails. The session sets
/// it, so neither has to import the other.

@ProviderFor(SessionExpiry)
final sessionExpiryProvider = SessionExpiryProvider._();

/// A hook the HTTP layer calls when a token refresh fails. The session sets
/// it, so neither has to import the other.
final class SessionExpiryProvider
    extends $NotifierProvider<SessionExpiry, Future<void> Function()> {
  /// A hook the HTTP layer calls when a token refresh fails. The session sets
  /// it, so neither has to import the other.
  SessionExpiryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionExpiryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionExpiryHash();

  @$internal
  @override
  SessionExpiry create() => SessionExpiry();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<void> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<void> Function()>(value),
    );
  }
}

String _$sessionExpiryHash() => r'b7af103b437438d4f4a9524480e50290a4ffce68';

/// A hook the HTTP layer calls when a token refresh fails. The session sets
/// it, so neither has to import the other.

abstract class _$SessionExpiry extends $Notifier<Future<void> Function()> {
  Future<void> Function() build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<Future<void> Function(), Future<void> Function()>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Future<void> Function(), Future<void> Function()>,
              Future<void> Function(),
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
