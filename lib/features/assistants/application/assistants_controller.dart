import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_problem.dart';
import 'package:monthra/core/network/api_providers.dart';
import 'package:monthra/features/assistants/data/assistants_api.dart';
import 'package:monthra/features/assistants/data/models/assistant.dart';
import 'package:monthra/features/auth/application/auth_controller.dart';
import 'package:monthra/features/auth/application/auth_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'assistants_controller.g.dart';

/// The connected AI assistants, or null while the server has the feature
/// off (`MCP_ENABLED`). Loaded while the settings show; reset when the
/// signed-in person changes. Refusals of [setPaused] and [disconnect] are
/// thrown for the card to show; the list stays as it was.
@Riverpod(retry: noProviderRetry)
class AssistantsController extends _$AssistantsController {
  AssistantsApi get _api => ref.read(assistantsApiProvider);

  @override
  Future<AssistantList?> build() async {
    final userId = ref.watch(
      authControllerProvider.select((s) => s is SignedIn ? s.me.id : null),
    );
    if (userId == null) return null;
    try {
      return await _api.list();
    } on ApiProblemException catch (e) {
      if (e.code != ProblemCode.notFound) rethrow;
      return null;
    }
  }

  /// Pauses or resumes assistant [id]. False when it was disconnected
  /// meanwhile: it leaves the list.
  Future<bool> setPaused(String id, {required bool paused}) async {
    try {
      final changed = await _api.setPaused(id, paused: paused);
      _replace(id, changed);
      return true;
    } on ApiProblemException catch (e) {
      if (e.code != ProblemCode.notFound) rethrow;
      _replace(id, null);
      return false;
    }
  }

  /// Disconnects assistant [id]. One already gone is what was asked for.
  Future<void> disconnect(String id) async {
    try {
      await _api.disconnect(id);
    } on ApiProblemException catch (e) {
      if (e.code != ProblemCode.notFound) rethrow;
    }
    _replace(id, null);
  }

  /// Puts [next] in the place of assistant [id]; null takes it out.
  void _replace(String id, Assistant? next) {
    if (!ref.mounted) return;
    final list = state.value;
    if (list == null) return;
    state = AsyncData(
      list.copyWith(
        assistants: [
          for (final a in list.assistants)
            if (a.id != id) a else ?next,
        ],
      ),
    );
  }
}
