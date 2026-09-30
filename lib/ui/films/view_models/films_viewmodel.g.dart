// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'films_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(filmsView)
final filmsViewProvider = FilmsViewFamily._();

final class FilmsViewProvider
    extends
        $FunctionalProvider<
          AsyncValue<FilmsView>,
          FilmsView,
          FutureOr<FilmsView>
        >
    with $FutureModifier<FilmsView>, $FutureProvider<FilmsView> {
  FilmsViewProvider._({
    required FilmsViewFamily super.from,
    required FilmFilter super.argument,
  }) : super(
         retry: null,
         name: r'filmsViewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$filmsViewHash();

  @override
  String toString() {
    return r'filmsViewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<FilmsView> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<FilmsView> create(Ref ref) {
    final argument = this.argument as FilmFilter;
    return filmsView(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FilmsViewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$filmsViewHash() => r'd007ec6a0fbcbb6167a561ccd1b367fd981cc059';

final class FilmsViewFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<FilmsView>, FilmFilter> {
  FilmsViewFamily._()
    : super(
        retry: null,
        name: r'filmsViewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FilmsViewProvider call(FilmFilter filter) =>
      FilmsViewProvider._(argument: filter, from: this);

  @override
  String toString() => r'filmsViewProvider';
}
