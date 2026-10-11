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

String _$titlesHash() => r'd748d9c50305d65fdfb7c83c05294a8e0f87a369';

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

String _$taxonomyHash() => r'bc0be0bc8aff0c70642b5979ae8c1f680ae15237';
