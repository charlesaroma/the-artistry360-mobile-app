// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(legalDoc)
final legalDocProvider = LegalDocFamily._();

final class LegalDocProvider
    extends
        $FunctionalProvider<AsyncValue<LegalDoc>, LegalDoc, FutureOr<LegalDoc>>
    with $FutureModifier<LegalDoc>, $FutureProvider<LegalDoc> {
  LegalDocProvider._({
    required LegalDocFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'legalDocProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$legalDocHash();

  @override
  String toString() {
    return r'legalDocProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<LegalDoc> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<LegalDoc> create(Ref ref) {
    final argument = this.argument as String;
    return legalDoc(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LegalDocProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$legalDocHash() => r'30568dce023091690cecdabb51a9f138eae93fde';

final class LegalDocFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<LegalDoc>, String> {
  LegalDocFamily._()
    : super(
        retry: null,
        name: r'legalDocProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LegalDocProvider call(String slug) =>
      LegalDocProvider._(argument: slug, from: this);

  @override
  String toString() => r'legalDocProvider';
}
