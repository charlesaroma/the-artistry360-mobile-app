// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_details_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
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

String _$titleHash() => r'4019ddc679be7d56e71695d28d7c09fdfef0913c';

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

/// Titles like this one, from the catalogue.

@ProviderFor(similarTitles)
final similarTitlesProvider = SimilarTitlesFamily._();

/// Titles like this one, from the catalogue.

final class SimilarTitlesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Film>>,
          List<Film>,
          FutureOr<List<Film>>
        >
    with $FutureModifier<List<Film>>, $FutureProvider<List<Film>> {
  /// Titles like this one, from the catalogue.
  SimilarTitlesProvider._({
    required SimilarTitlesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'similarTitlesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$similarTitlesHash();

  @override
  String toString() {
    return r'similarTitlesProvider'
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
    return similarTitles(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SimilarTitlesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$similarTitlesHash() => r'0aaef2441bec11d1600aa3e569e0349c2c8669bc';

/// Titles like this one, from the catalogue.

final class SimilarTitlesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Film>>, String> {
  SimilarTitlesFamily._()
    : super(
        retry: null,
        name: r'similarTitlesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Titles like this one, from the catalogue.

  SimilarTitlesProvider call(String id) =>
      SimilarTitlesProvider._(argument: id, from: this);

  @override
  String toString() => r'similarTitlesProvider';
}

@ProviderFor(playAction)
final playActionProvider = PlayActionFamily._();

final class PlayActionProvider
    extends $FunctionalProvider<PlayAction, PlayAction, PlayAction>
    with $Provider<PlayAction> {
  PlayActionProvider._({
    required PlayActionFamily super.from,
    required Film super.argument,
  }) : super(
         retry: null,
         name: r'playActionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$playActionHash();

  @override
  String toString() {
    return r'playActionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<PlayAction> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PlayAction create(Ref ref) {
    final argument = this.argument as Film;
    return playAction(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlayAction value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlayAction>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PlayActionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$playActionHash() => r'249d9d7a35b6b4b8dc508674d318a6c694b84d75';

final class PlayActionFamily extends $Family
    with $FunctionalFamilyOverride<PlayAction, Film> {
  PlayActionFamily._()
    : super(
        retry: null,
        name: r'playActionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PlayActionProvider call(Film film) =>
      PlayActionProvider._(argument: film, from: this);

  @override
  String toString() => r'playActionProvider';
}
