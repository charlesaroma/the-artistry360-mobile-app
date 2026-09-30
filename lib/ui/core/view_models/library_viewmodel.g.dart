// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MyLibrary)
final myLibraryProvider = MyLibraryProvider._();

final class MyLibraryProvider
    extends $AsyncNotifierProvider<MyLibrary, Library> {
  MyLibraryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myLibraryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myLibraryHash();

  @$internal
  @override
  MyLibrary create() => MyLibrary();
}

String _$myLibraryHash() => r'3ee4a675c4833ee8d2e8664e63ec4343543b45d4';

abstract class _$MyLibrary extends $AsyncNotifier<Library> {
  FutureOr<Library> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Library>, Library>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Library>, Library>,
              AsyncValue<Library>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
