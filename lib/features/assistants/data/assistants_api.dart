import 'package:monthra/core/network/api_body.dart';
import 'package:monthra/core/network/api_client.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_providers.dart';
import 'package:monthra/features/assistants/data/models/assistant.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'assistants_api.g.dart';

@Riverpod(keepAlive: true)
AssistantsApi assistantsApi(Ref ref) =>
    AssistantsApi(ref.watch(apiClientProvider));

/// The AI assistants of the account (`/assistants`): the requests to
/// connect and the connected ones. Every failure is an [ApiException]; while
/// the server has the feature off every route is a `404 not_found`.
class AssistantsApi {
  const new(this._api);

  final ApiClient _api;

  /// Who asks to connect in request [id]. The first person to read it owns
  /// it: to anyone else, or once answered or expired, it is a
  /// `404 assistant_request_invalid`.
  Future<AssistantRequest> request(String id) async {
    final response = await _api.get<Map<String, Object?>>(_request(id));
    return readJson<AssistantRequest>(response.data, AssistantRequest.fromJson);
  }

  /// Connects the assistant of request [id] after the password and, with
  /// two-step verification on, a [code] (empty without it). Answers the
  /// address to go to, which carries a code good for a minute: never logged.
  Future<String> approve(
    String id, {
    required String password,
    required String code,
  }) async {
    final response = await _api.post<Map<String, Object?>>(
      '${_request(id)}/approve',
      data: {'password': password, if (code.isNotEmpty) 'code': code},
    );
    return readJson<String>(response.data, _returnAddress);
  }

  /// Refuses request [id]. Answers the address to go to.
  Future<String> deny(String id) async {
    final response = await _api.post<Map<String, Object?>>(
      '${_request(id)}/deny',
    );
    return readJson<String>(response.data, _returnAddress);
  }

  Future<AssistantList> list() async {
    final response = await _api.get<Map<String, Object?>>('/assistants');
    return readJson<AssistantList>(response.data, AssistantList.fromJson);
  }

  /// Pauses assistant [id] (it stays connected and reads nothing) or
  /// resumes it.
  Future<Assistant> setPaused(String id, {required bool paused}) async {
    final response = await _api.patch<Map<String, Object?>>(
      _assistant(id),
      data: {'paused': paused},
    );
    return readJson<Assistant>(response.data, Assistant.fromJson);
  }

  /// Disconnects assistant [id]: its access ends at once.
  Future<void> disconnect(String id) => _api.delete<void>(_assistant(id));

  static String _assistant(String id) =>
      '/assistants/${Uri.encodeComponent(id)}';

  static String _request(String id) =>
      '/assistants/requests/${Uri.encodeComponent(id)}';

  static String _returnAddress(Map<String, Object?> json) {
    final address = json['redirectTo']! as String;
    if (!isReturnAddress(address)) {
      throw const FormatException('not an address to return to');
    }
    return address;
  }
}

/// Whether the browser may be sent to [address]: `https`, or `http` on this
/// computer, where a command-line assistant waits for the answer. The same
/// rule as the server's; never a `javascript:` or an app's own scheme.
bool isReturnAddress(String address) {
  final uri = Uri.tryParse(address);
  if (uri == null || uri.host.isEmpty || uri.userInfo.isNotEmpty) return false;
  return switch (uri.scheme) {
    'https' => true,
    'http' => const {'localhost', '127.0.0.1', '::1'}.contains(uri.host),
    _ => false,
  };
}
