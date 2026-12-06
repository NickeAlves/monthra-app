// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transactions_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(transactionsApi)
final transactionsApiProvider = TransactionsApiProvider._();

final class TransactionsApiProvider
    extends
        $FunctionalProvider<TransactionsApi, TransactionsApi, TransactionsApi>
    with $Provider<TransactionsApi> {
  TransactionsApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'transactionsApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$transactionsApiHash();

  @$internal
  @override
  $ProviderElement<TransactionsApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TransactionsApi create(Ref ref) {
    return transactionsApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransactionsApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransactionsApi>(value),
    );
  }
}

String _$transactionsApiHash() => r'1eb06cb03e887e2ba87fa05e9a87f347c6bb4506';
