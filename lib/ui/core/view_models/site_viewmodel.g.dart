// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'site_viewmodel.dart';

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

String _$siteConfigHash() => r'8db289d66b560af6dd78fe9f67ebe4e569b46a6a';
