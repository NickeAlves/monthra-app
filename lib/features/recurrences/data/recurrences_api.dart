import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/network/api_body.dart';
import 'package:monthra/core/network/api_client.dart';
import 'package:monthra/core/network/api_providers.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recurrences_api.g.dart';

@Riverpod(keepAlive: true)
RecurrencesApi recurrencesApi(Ref ref) =>
    RecurrencesApi(ref.watch(apiClientProvider));

/// The recurrence routes of the API (the OpenAPI's `recurrences` tag).
/// Every call but `delete` sends `today` (the reader's civil day) as
/// `asOf`: the server first creates the occurrences due up to it. Every
/// failure is an `ApiException`.
class RecurrencesApi {
  const new(this._api);

  final ApiClient _api;

  static const String _root = '/recurrences';

  static String _path(String id) => '$_root/${Uri.encodeComponent(id)}';

  static Recurrence _recurrence(Map<String, Object?>? data) =>
      readJson<Recurrence>(data, Recurrence.fromJson);

  static Map<String, Object?> _asOf(DateTime? today) => {
    if (today != null) 'asOf': civilDate(today),
  };

  /// Every recurrence of the caller (at most 200), ended ones included,
  /// oldest first.
  Future<List<Recurrence>> list({DateTime? today}) async {
    final response = await _api.get<Map<String, Object?>>(
      _root,
      query: _asOf(today),
    );
    return readJson<List<Recurrence>>(
      response.data,
      (json) => [
        for (final r in json['recurrences']! as List<Object?>)
          Recurrence.fromJson(r! as Map<String, Object?>),
      ],
    );
  }

  /// Creates [draft] and the occurrences already due (a start in the
  /// past creates its history); `409 limit_reached` past
  /// [RecurrenceLimits.maxRecurrences].
  Future<Recurrence> create(RecurrenceDraft draft, {DateTime? today}) async {
    final response = await _api.post<Map<String, Object?>>(
      _root,
      data: draft.toJson(),
      query: _asOf(today),
    );
    return _recurrence(response.data);
  }

  /// Applies [changes] to the next occurrences of recurrence [id]; the
  /// ones already created stay. A new start must come after its last
  /// occurrence (`startDate: out_of_range`).
  Future<Recurrence> update(
    String id,
    RecurrenceChanges changes, {
    DateTime? today,
  }) async {
    final response = await _api.patch<Map<String, Object?>>(
      _path(id),
      data: changes.toJson(),
      query: _asOf(today),
    );
    return _recurrence(response.data);
  }

  /// Stops recurrence [id] for good; the transactions it created stay.
  Future<void> delete(String id) => _api.delete<void>(_path(id));

  /// The occurrences not created yet from [from] (after [today] when
  /// null) through [to] (30 days after the later of the two when null),
  /// the earliest first, at most 1000. [to] reaches at most
  /// [RecurrenceLimits.maxUpcomingDays] past today.
  Future<List<UpcomingOccurrence>> upcoming({
    DateTime? from,
    DateTime? to,
    DateTime? today,
  }) async {
    final response = await _api.get<Map<String, Object?>>(
      '$_root/upcoming',
      query: {
        if (from != null) 'from': civilDate(from),
        if (to != null) 'to': civilDate(to),
        ..._asOf(today),
      },
    );
    return readJson<List<UpcomingOccurrence>>(
      response.data,
      (json) => [
        for (final o in json['occurrences']! as List<Object?>)
          UpcomingOccurrence.fromJson(o! as Map<String, Object?>),
      ],
    );
  }
}
