// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assistants_api.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(assistantsApi)
final assistantsApiProvider = AssistantsApiProvider._();

final class AssistantsApiProvider
    extends $FunctionalProvider<AssistantsApi, AssistantsApi, AssistantsApi>
    with $Provider<AssistantsApi> {
  AssistantsApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'assistantsApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$assistantsApiHash();

  @$internal
  @override
  $ProviderElement<AssistantsApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AssistantsApi create(Ref ref) {
    return assistantsApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AssistantsApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AssistantsApi>(value),
    );
  }
}

String _$assistantsApiHash() => r'1092037d902e3d37ad0687e7174cada31ebd2413';
