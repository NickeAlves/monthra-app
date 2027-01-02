// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assistants_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The connected AI assistants, or null while the server has the feature
/// off (`MCP_ENABLED`). Loaded while the settings show; reset when the
/// signed-in person changes. Refusals of [setPaused] and [disconnect] are
/// thrown for the card to show; the list stays as it was.

@ProviderFor(AssistantsController)
final assistantsControllerProvider = AssistantsControllerProvider._();

/// The connected AI assistants, or null while the server has the feature
/// off (`MCP_ENABLED`). Loaded while the settings show; reset when the
/// signed-in person changes. Refusals of [setPaused] and [disconnect] are
/// thrown for the card to show; the list stays as it was.
final class AssistantsControllerProvider
    extends $AsyncNotifierProvider<AssistantsController, AssistantList?> {
  /// The connected AI assistants, or null while the server has the feature
  /// off (`MCP_ENABLED`). Loaded while the settings show; reset when the
  /// signed-in person changes. Refusals of [setPaused] and [disconnect] are
  /// thrown for the card to show; the list stays as it was.
  AssistantsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: noProviderRetry,
        name: r'assistantsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$assistantsControllerHash();

  @$internal
  @override
  AssistantsController create() => AssistantsController();
}

String _$assistantsControllerHash() =>
    r'20d90945b3339ea0ea3516c52788a0d5c0973dec';

/// The connected AI assistants, or null while the server has the feature
/// off (`MCP_ENABLED`). Loaded while the settings show; reset when the
/// signed-in person changes. Refusals of [setPaused] and [disconnect] are
/// thrown for the card to show; the list stays as it was.

abstract class _$AssistantsController extends $AsyncNotifier<AssistantList?> {
  FutureOr<AssistantList?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AssistantList?>, AssistantList?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AssistantList?>, AssistantList?>,
              AsyncValue<AssistantList?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
