// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'investments_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(investmentsApi)
final investmentsApiProvider = InvestmentsApiProvider._();

final class InvestmentsApiProvider
    extends $FunctionalProvider<InvestmentsApi, InvestmentsApi, InvestmentsApi>
    with $Provider<InvestmentsApi> {
  InvestmentsApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'investmentsApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$investmentsApiHash();

  @$internal
  @override
  $ProviderElement<InvestmentsApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  InvestmentsApi create(Ref ref) {
    return investmentsApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InvestmentsApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InvestmentsApi>(value),
    );
  }
}

String _$investmentsApiHash() => r'df0dd031aa875bd1a5596e6597ae6d4965330f04';
