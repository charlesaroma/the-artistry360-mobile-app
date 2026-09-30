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

String _$titleHash() => r'f0147d36d7087e7283785975a48a283f4e1c98bc';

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
