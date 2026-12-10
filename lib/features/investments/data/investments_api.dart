import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/network/api_body.dart';
import 'package:monthra/core/network/api_client.dart';
import 'package:monthra/core/network/api_providers.dart';
import 'package:monthra/features/investments/data/models/investment.dart';
import 'package:monthra/features/investments/data/models/investment_drafts.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'investments_api.g.dart';

@Riverpod(keepAlive: true)
InvestmentsApi investmentsApi(Ref ref) =>
    InvestmentsApi(ref.watch(apiClientProvider));

/// The investment routes of the API (the OpenAPI's `investments` tag).
/// Positions are rebuilt by the server on every read; a movement write
/// sends `today` (the reader's civil day) as `asOf`, since no movement may
/// come after it. Every failure is an `ApiException`.
class InvestmentsApi {
  const new(this._api);

  final ApiClient _api;

  static const String _root = '/investments';

  static String _path(String id) => '$_root/${Uri.encodeComponent(id)}';

  static String _movements(String id) => '${_path(id)}/movements';

  static String _movement(String id, String movementId) =>
      '${_movements(id)}/${Uri.encodeComponent(movementId)}';

  /// The API's largest page of movements.
  static const int pageSize = 50;

  static Investment _investment(Map<String, Object?>? data) =>
      readJson<Investment>(data, Investment.fromJson);

  static Movement _move(Map<String, Object?>? data) =>
      readJson<Movement>(data, Movement.fromJson);

  static Map<String, Object?> _asOf(DateTime? today) => {
    if (today != null) 'asOf': civilDate(today),
  };

  /// Every investment with its position and the totals by currency.
  Future<Portfolio> portfolio() async {
    final response = await _api.get<Map<String, Object?>>(_root);
    return readJson<Portfolio>(response.data, Portfolio.fromJson);
  }

  /// Creates [draft]; `409 limit_reached` past 200 investments.
  Future<Investment> create(InvestmentDraft draft) async {
    final response = await _api.post<Map<String, Object?>>(
      _root,
      data: draft.toJson(),
    );
    return _investment(response.data);
  }

  Future<Investment> update(String id, InvestmentChanges changes) async {
    final response = await _api.patch<Map<String, Object?>>(
      _path(id),
      data: changes.toJson(),
    );
    return _investment(response.data);
  }

  /// Deletes investment [id] with all its movements.
  Future<void> delete(String id) => _api.delete<void>(_path(id));

  /// Investment [id]'s movements, newest first, [pageSize] at a time.
  Future<MovementPage> movements(
    String id, {
    MovementType? type,
    String? cursor,
  }) async {
    final response = await _api.get<Map<String, Object?>>(
      _movements(id),
      query: {
        if (type != null) 'type': type.name,
        'limit': pageSize,
        'cursor': ?cursor,
      },
    );
    return readJson<MovementPage>(
      response.data,
      (json) => (
        items: [
          for (final item in json['movements']! as List<Object?>)
            Movement.fromJson(item! as Map<String, Object?>),
        ],
        nextCursor: json['nextCursor'] as String?,
      ),
    );
  }

  /// Records [draft]: `422 quantity: exceeds_position` for a sale beyond
  /// what is held that day, `409 limit_reached` past 5000 movements.
  Future<Movement> createMovement(
    String id,
    MovementDraft draft, {
    DateTime? today,
  }) async {
    final response = await _api.post<Map<String, Object?>>(
      _movements(id),
      data: draft.toJson(),
      query: _asOf(today),
    );
    return _move(response.data);
  }

  Future<Movement> updateMovement(
    String id,
    String movementId,
    MovementChanges changes, {
    DateTime? today,
  }) async {
    final response = await _api.patch<Map<String, Object?>>(
      _movement(id, movementId),
      data: changes.toJson(),
      query: _asOf(today),
    );
    return _move(response.data);
  }

  /// Deletes a movement; `409 exceeds_position` when a later sale would
  /// then sell more than is held.
  Future<void> deleteMovement(String id, String movementId) =>
      _api.delete<void>(_movement(id, movementId));
}
