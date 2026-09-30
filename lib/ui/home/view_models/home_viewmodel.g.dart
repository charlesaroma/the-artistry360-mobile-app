// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Hero, rows and community card, ready to draw.

@ProviderFor(homeLayout)
final homeLayoutProvider = HomeLayoutProvider._();

/// Hero, rows and community card, ready to draw.

final class HomeLayoutProvider
    extends
        $FunctionalProvider<
          AsyncValue<HomeLayout>,
          HomeLayout,
          FutureOr<HomeLayout>
        >
    with $FutureModifier<HomeLayout>, $FutureProvider<HomeLayout> {
  /// Hero, rows and community card, ready to draw.
  HomeLayoutProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeLayoutProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeLayoutHash();

  @$internal
  @override
  $FutureProviderElement<HomeLayout> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<HomeLayout> create(Ref ref) {
    return homeLayout(ref);
  }
}

String _$homeLayoutHash() => r'4fd3d9755f9b85261a24a4396bd7816f1408f653';
