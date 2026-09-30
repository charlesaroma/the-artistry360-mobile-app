// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalogue_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every published title. Kept 10 minutes after the last screen stops using
/// it, so going back is instant (the web's `staleTime`/`gcTime`).

@ProviderFor(titles)
final titlesProvider = TitlesProvider._();

/// Every published title. Kept 10 minutes after the last screen stops using
/// it, so going back is instant (the web's `staleTime`/`gcTime`).

final class TitlesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Film>>,
          List<Film>,
          FutureOr<List<Film>>
        >
    with $FutureModifier<List<Film>>, $FutureProvider<List<Film>> {
  /// Every published title. Kept 10 minutes after the last screen stops using
  /// it, so going back is instant (the web's `staleTime`/`gcTime`).
  TitlesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'titlesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$titlesHash();

  @$internal
  @override
  $FutureProviderElement<List<Film>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Film>> create(Ref ref) {
    return titles(ref);
  }
}

String _$titlesHash() => r'1b3f9246ce091d8fcf91588729058faab8dd1852';

/// Types and categories, for filters and labels. They rarely change.

@ProviderFor(taxonomy)
final taxonomyProvider = TaxonomyProvider._();

/// Types and categories, for filters and labels. They rarely change.

final class TaxonomyProvider
    extends
        $FunctionalProvider<AsyncValue<Taxonomy>, Taxonomy, FutureOr<Taxonomy>>
    with $FutureModifier<Taxonomy>, $FutureProvider<Taxonomy> {
  /// Types and categories, for filters and labels. They rarely change.
  TaxonomyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taxonomyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taxonomyHash();

  @$internal
  @override
  $FutureProviderElement<Taxonomy> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Taxonomy> create(Ref ref) {
    return taxonomy(ref);
  }
}

String _$taxonomyHash() => r'8b2fd0ab5acd8911b8cbc6ee86b4922d1693ae20';
