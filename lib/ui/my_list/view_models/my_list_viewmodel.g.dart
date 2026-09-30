// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_list_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Continue watching and Saved, as titles, in the library's order.

@ProviderFor(myListView)
final myListViewProvider = MyListViewProvider._();

/// Continue watching and Saved, as titles, in the library's order.

final class MyListViewProvider
    extends
        $FunctionalProvider<
          AsyncValue<MyListView>,
          MyListView,
          FutureOr<MyListView>
        >
    with $FutureModifier<MyListView>, $FutureProvider<MyListView> {
  /// Continue watching and Saved, as titles, in the library's order.
  MyListViewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myListViewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myListViewHash();

  @$internal
  @override
  $FutureProviderElement<MyListView> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<MyListView> create(Ref ref) {
    return myListView(ref);
  }
}

String _$myListViewHash() => r'8f7705078f8310d2e455341c2193aeef40d225ba';
