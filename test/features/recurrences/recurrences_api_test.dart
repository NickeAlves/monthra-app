import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_problem.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/recurrences/data/recurrences_api.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/domain/transactions_query.dart';

import '../../helpers/fake_api.dart';
import '../../helpers/finance_fixtures.dart';
import '../../helpers/profile_server.dart';

void main() {
  late ProfileServer server;
  late RecurrencesApi api;

  setUp(() {
    server = ProfileServer();
    api = RecurrencesApi(fakeApi(server.adapter).api);
  });

  test("list sends the reader's day and reads every recurrence", () async {
    final list = await api.list(today: testNow);

    expect(server.adapter.sent.single.path, '/api/v1/recurrences');
    expect(server.adapter.sent.single.query, {'asOf': '2026-11-23'});
    expect(list, hasLength(7));
    expect(list.where((r) => !r.active).map((r) => r.id), ['r-magazine']);
  });

  test('create posts the draft with the day and answers it', () async {
    final saved = await api.create(
      RecurrenceDraft(
        kind: TransactionKind.expense,
        accountId: 'acc-checking',
        amount: 4990,
        startDate: DateTime(2026, 11, 2),
        frequency: RecurrenceFrequency.weekly,
        categoryId: 'cat-health',
        description: 'Academia',
        count: 6,
      ),
      today: testNow,
    );

    final sent = server.adapter.sent.single;
    expect(sent.method, 'POST');
    expect(sent.query, {'asOf': '2026-11-23'});
    expect(sent.data, {
      'kind': 'expense',
      'accountId': 'acc-checking',
      'amount': 4990,
      'categoryId': 'cat-health',
      'description': 'Academia',
      'frequency': 'weekly',
      'interval': 1,
      'startDate': '2026-11-02',
      'count': 6,
    });
    // Four of six were due by the 23rd.
    expect(saved.endDate, DateTime(2026, 12, 7));
    expect(saved.lastDate, DateTime(2026, 11, 23));
    expect(saved.nextDate, DateTime(2026, 11, 30));
    expect(
      server.transactions.items.where(
        (t) => (t['recurrence'] as Map?)?['id'] == saved.id,
      ),
      hasLength(4),
    );
  });

  test('update patches the changes; delete names the id', () async {
    final saved = await api.update(
      'r-course',
      const RecurrenceChanges(amount: 21000, removeEnd: true),
      today: testNow,
    );
    await api.delete('r-magazine');

    final [patch, delete] = server.adapter.sent;
    expect(patch.method, 'PATCH');
    expect(patch.path, '/api/v1/recurrences/r-course');
    expect(patch.data, {'amount': 21000, 'endDate': ''});
    expect(patch.query, {'asOf': '2026-11-23'});
    expect(saved.endDate, isNull);
    expect(delete.method, 'DELETE');
    expect(delete.path, '/api/v1/recurrences/r-magazine');
    expect(
      server.recurrences.items.map((r) => r['id']),
      isNot(contains('r-magazine')),
    );
  });

  test('a refused start reads as a field error', () async {
    await expectLater(
      api.update(
        'r-rent',
        RecurrenceChanges(startDate: DateTime(2026, 11, 10)),
      ),
      throwsA(
        isA<ApiProblemException>().having(
          (e) => e.problem.errors.single.knownCode,
          'code',
          FieldCode.outOfRange,
        ),
      ),
    );
  });

  test('upcoming asks for a stretch of days', () async {
    final list = await api.upcoming(
      from: DateTime(2026, 12),
      to: DateTime(2026, 12, 10),
      today: testNow,
    );

    expect(server.adapter.sent.single.path, '/api/v1/recurrences/upcoming');
    expect(server.adapter.sent.single.query, {
      'from': '2026-12-01',
      'to': '2026-12-10',
      'asOf': '2026-11-23',
    });
    expect(list.map((o) => (civilDate(o.date), o.recurrenceId)), [
      ('2026-12-01', 'r-course'),
      ('2026-12-04', 'r-savings'),
      ('2026-12-05', 'r-salary'),
      ('2026-12-10', 'r-rent'),
    ]);
    expect(list.first.invoiceMonth, const YearMonth(2026, 12));
  });

  test('a recurrence query asks for its occurrences, any day', () {
    const query = TransactionsQuery(month: testMonth, recurrenceId: 'r-stream');
    expect(query.toApi(), {'recurrenceId': 'r-stream'});
    expect(
      TransactionsQuery.fromUri(
        Uri.parse(query.location(testMonth)),
        testMonth,
      ).recurrenceId,
      isNull,
    );
  });

  test('an unreadable list is an unexpected answer', () async {
    server.fail('/api/v1/recurrences', Reply.json({'recurrences': 'none'}));
    await expectLater(api.list(), throwsA(isA<UnexpectedApiException>()));
  });
}
