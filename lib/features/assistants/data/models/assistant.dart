import 'package:freezed_annotation/freezed_annotation.dart';

part 'assistant.freezed.dart';
part 'assistant.g.dart';

/// The one permission there is: reading the finances.
const String assistantScopeRead = 'finance:read';

/// An AI assistant connected to the account (`GET /assistants`).
@freezed
abstract class Assistant with _$Assistant {
  const factory({
    required String id,

    /// The name the assistant gives itself: always shown with [clientHost].
    required String clientName,

    /// The domain the server checked it against.
    required String clientHost,
    required List<String> scopes,
    required bool paused,
    DateTime? connectedAt,

    /// Null until it first reads something.
    DateTime? lastUsedAt,
  }) = _Assistant;

  factory fromJson(Map<String, Object?> json) => _$AssistantFromJson(json);
}

/// The connected assistants and the address a new one is given.
@freezed
abstract class AssistantList with _$AssistantList {
  const factory({required String mcpUrl, required List<Assistant> assistants}) =
      _AssistantList;

  factory fromJson(Map<String, Object?> json) => _$AssistantListFromJson(json);
}

/// An assistant asking to connect (`GET /assistants/requests/{id}`).
@freezed
abstract class AssistantRequest with _$AssistantRequest {
  const factory({
    /// See [Assistant.clientName].
    required String clientName,
    required String clientHost,
    required List<String> scopes,
  }) = _AssistantRequest;

  factory fromJson(Map<String, Object?> json) =>
      _$AssistantRequestFromJson(json);
}
