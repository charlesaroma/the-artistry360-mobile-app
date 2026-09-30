// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Routes match the stream site's URLs (/title/:id), so shared links can open
/// the app later (docs/README.md, deep links). Signed-out members only see
/// sign-in; the splash shows while the saved session is checked.

@ProviderFor(router)
final routerProvider = RouterProvider._();

/// Routes match the stream site's URLs (/title/:id), so shared links can open
/// the app later (docs/README.md, deep links). Signed-out members only see
/// sign-in; the splash shows while the saved session is checked.

final class RouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Routes match the stream site's URLs (/title/:id), so shared links can open
  /// the app later (docs/README.md, deep links). Signed-out members only see
  /// sign-in; the splash shows while the saved session is checked.
  RouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routerHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return router(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$routerHash() => r'481a5555d080c299887023df88de8ba953d3c1d9';
