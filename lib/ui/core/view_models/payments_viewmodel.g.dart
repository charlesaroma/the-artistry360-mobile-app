// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payments_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Plans and film rentals with the store's prices, kept 30 minutes.

@ProviderFor(storeCatalog)
final storeCatalogProvider = StoreCatalogProvider._();

/// Plans and film rentals with the store's prices, kept 30 minutes.

final class StoreCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<StoreCatalog>,
          StoreCatalog,
          FutureOr<StoreCatalog>
        >
    with $FutureModifier<StoreCatalog>, $FutureProvider<StoreCatalog> {
  /// Plans and film rentals with the store's prices, kept 30 minutes.
  StoreCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'storeCatalogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$storeCatalogHash();

  @$internal
  @override
  $FutureProviderElement<StoreCatalog> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<StoreCatalog> create(Ref ref) {
    return storeCatalog(ref);
  }
}

String _$storeCatalogHash() => r'536a387aebcde18a7b5e3bc939c76945f2ef08c4';

/// Purchases confirmed later (renewals, restores, Ask to Buy). `app.dart`
/// listens and updates the session.

@ProviderFor(purchaseUpdates)
final purchaseUpdatesProvider = PurchaseUpdatesProvider._();

/// Purchases confirmed later (renewals, restores, Ask to Buy). `app.dart`
/// listens and updates the session.

final class PurchaseUpdatesProvider
    extends $FunctionalProvider<AsyncValue<Member>, Member, Stream<Member>>
    with $FutureModifier<Member>, $StreamProvider<Member> {
  /// Purchases confirmed later (renewals, restores, Ask to Buy). `app.dart`
  /// listens and updates the session.
  PurchaseUpdatesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'purchaseUpdatesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$purchaseUpdatesHash();

  @$internal
  @override
  $StreamProviderElement<Member> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Member> create(Ref ref) {
    return purchaseUpdates(ref);
  }
}

String _$purchaseUpdatesHash() => r'e67b4dec04a7a7cfb7e4c537a172373015337cbf';

/// The item being bought right now (a plan id or a title id), or null.

@ProviderFor(Checkout)
final checkoutProvider = CheckoutProvider._();

/// The item being bought right now (a plan id or a title id), or null.
final class CheckoutProvider extends $NotifierProvider<Checkout, String?> {
  /// The item being bought right now (a plan id or a title id), or null.
  CheckoutProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'checkoutProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$checkoutHash();

  @$internal
  @override
  Checkout create() => Checkout();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$checkoutHash() => r'09949b09588c4daff1a938a274ef6dd47c1b7822';

/// The item being bought right now (a plan id or a title id), or null.

abstract class _$Checkout extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
