// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Search results for [query]; each query is its own cached entry.

@ProviderFor(searchResults)
final searchResultsProvider = SearchResultsFamily._();

/// Search results for [query]; each query is its own cached entry.

final class SearchResultsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Film>>,
          List<Film>,
          FutureOr<List<Film>>
        >
    with $FutureModifier<List<Film>>, $FutureProvider<List<Film>> {
  /// Search results for [query]; each query is its own cached entry.
  SearchResultsProvider._({
    required SearchResultsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'searchResultsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$searchResultsHash();

  @override
  String toString() {
    return r'searchResultsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Film>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Film>> create(Ref ref) {
    final argument = this.argument as String;
    return searchResults(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SearchResultsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$searchResultsHash() => r'ff23abccb97882bb95387582eee85084b1db079e';

/// Search results for [query]; each query is its own cached entry.

final class SearchResultsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Film>>, String> {
  SearchResultsFamily._()
    : super(
        retry: null,
        name: r'searchResultsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Search results for [query]; each query is its own cached entry.

  SearchResultsProvider call(String query) =>
      SearchResultsProvider._(argument: query, from: this);

  @override
  String toString() => r'searchResultsProvider';
}

/// The member's recent searches, newest first. Empty when signed out, and
/// reloaded for whoever signs in next.

@ProviderFor(RecentSearches)
final recentSearchesProvider = RecentSearchesProvider._();

/// The member's recent searches, newest first. Empty when signed out, and
/// reloaded for whoever signs in next.
final class RecentSearchesProvider
    extends $AsyncNotifierProvider<RecentSearches, List<String>> {
  /// The member's recent searches, newest first. Empty when signed out, and
  /// reloaded for whoever signs in next.
  RecentSearchesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentSearchesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentSearchesHash();

  @$internal
  @override
  RecentSearches create() => RecentSearches();
}

String _$recentSearchesHash() => r'08588bf96da6b82db1448e060415ba714a3dabf7';

/// The member's recent searches, newest first. Empty when signed out, and
/// reloaded for whoever signs in next.

abstract class _$RecentSearches extends $AsyncNotifier<List<String>> {
  FutureOr<List<String>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<String>>, List<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<String>>, List<String>>,
              AsyncValue<List<String>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
