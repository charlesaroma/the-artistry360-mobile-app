// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Studio's Home settings, kept 10 minutes after Home stops using them.

@ProviderFor(siteConfig)
final siteConfigProvider = SiteConfigProvider._();

/// The Studio's Home settings, kept 10 minutes after Home stops using them.

final class SiteConfigProvider
    extends
        $FunctionalProvider<
          AsyncValue<SiteConfig>,
          SiteConfig,
          FutureOr<SiteConfig>
        >
    with $FutureModifier<SiteConfig>, $FutureProvider<SiteConfig> {
  /// The Studio's Home settings, kept 10 minutes after Home stops using them.
  SiteConfigProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'siteConfigProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$siteConfigHash();

  @$internal
  @override
  $FutureProviderElement<SiteConfig> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<SiteConfig> create(Ref ref) {
    return siteConfig(ref);
  }
}

String _$siteConfigHash() => r'a597ca8bb2ca247c31452e6ff7a7084c654f3071';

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
