// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalogue_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The catalogue port. Declared here, bound in `app/di.dart` (demo or HTTP),
/// and overridden with fakes in tests.

@ProviderFor(catalogueRepository)
final catalogueRepositoryProvider = CatalogueRepositoryProvider._();

/// The catalogue port. Declared here, bound in `app/di.dart` (demo or HTTP),
/// and overridden with fakes in tests.

final class CatalogueRepositoryProvider
    extends
        $FunctionalProvider<
          CatalogueRepository,
          CatalogueRepository,
          CatalogueRepository
        >
    with $Provider<CatalogueRepository> {
  /// The catalogue port. Declared here, bound in `app/di.dart` (demo or HTTP),
  /// and overridden with fakes in tests.
  CatalogueRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogueRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogueRepositoryHash();

  @$internal
  @override
  $ProviderElement<CatalogueRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CatalogueRepository create(Ref ref) {
    return catalogueRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CatalogueRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CatalogueRepository>(value),
    );
  }
}

String _$catalogueRepositoryHash() =>
    r'bf0e4b79cffd8debba2b2ab704a50c7683a83e8f';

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

String _$titlesHash() => r'ff4d96edaf9684723afa4fb95e367422a4d3d341';

/// One title; the id is its cache key, like `["site", "title", id]` on the web.

@ProviderFor(title)
final titleProvider = TitleFamily._();

/// One title; the id is its cache key, like `["site", "title", id]` on the web.

final class TitleProvider
    extends $FunctionalProvider<AsyncValue<Film>, Film, FutureOr<Film>>
    with $FutureModifier<Film>, $FutureProvider<Film> {
  /// One title; the id is its cache key, like `["site", "title", id]` on the web.
  TitleProvider._({
    required TitleFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'titleProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleHash();

  @override
  String toString() {
    return r'titleProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Film> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Film> create(Ref ref) {
    final argument = this.argument as String;
    return title(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TitleProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleHash() => r'e29a3d7c6c17207cccf2bdfa4a70089e81aef25f';

/// One title; the id is its cache key, like `["site", "title", id]` on the web.

final class TitleFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Film>, String> {
  TitleFamily._()
    : super(
        retry: null,
        name: r'titleProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One title; the id is its cache key, like `["site", "title", id]` on the web.

  TitleProvider call(String id) => TitleProvider._(argument: id, from: this);

  @override
  String toString() => r'titleProvider';
}
