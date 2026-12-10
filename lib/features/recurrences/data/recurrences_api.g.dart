// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurrences_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(recurrencesApi)
final recurrencesApiProvider = RecurrencesApiProvider._();

final class RecurrencesApiProvider
    extends $FunctionalProvider<RecurrencesApi, RecurrencesApi, RecurrencesApi>
    with $Provider<RecurrencesApi> {
  RecurrencesApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recurrencesApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recurrencesApiHash();

  @$internal
  @override
  $ProviderElement<RecurrencesApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RecurrencesApi create(Ref ref) {
    return recurrencesApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecurrencesApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecurrencesApi>(value),
    );
  }
}

String _$recurrencesApiHash() => r'e33a68ec71e86cf32b9f647342a57a414d95a127';
