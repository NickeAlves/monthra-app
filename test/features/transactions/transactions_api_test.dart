import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/app/overrides.dart';
import 'package:monthra/core/data/data_revision.dart';
import 'package:monthra/core/dates/clock.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_providers.dart';
import 'package:monthra/core/network/session_refresher.dart';
import 'package:monthra/core/security/token_store.dart';
import 'package:monthra/features/auth/application/auth_controller.dart';
import 'package:monthra/features/auth/application/auth_state.dart';
import 'package:monthra/features/auth/data/models/me.dart';
import 'package:monthra/features/settings/preferences/data/preferences_store.dart';
import 'package:monthra/features/transactions/application/transactions_providers.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/data/transactions_api.dart';
import 'package:monthra/features/transactions/domain/transactions_query.dart';

import '../../helpers/app.dart';
import '../../helpers/auth_fixtures.dart';
import '../../helpers/fake_api.dart';
import '../../helpers/finance_fixtures.dart';
import '../../helpers/profile_server.dart';
import '../../helpers/stub_auth.dart';
import '../../helpers/transaction_store.dart';

ProviderContainer _signedIn(ProfileServer server) => ProviderContainer.test(
  overrides: [
    ...appOverrides(env: localEnv, preferences: MemoryPreferencesStore()),
    httpAdapterProvider.overrideWithValue(server.adapter),
    sessionModeProvider.overrideWithValue(SessionMode.bearer),
    tokenStoreProvider.overrideWithValue(MemoryTokenStore(savedTokens)),
    clockProvider.overrideWithValue(() => testNow),
    authControllerProvider.overrideWith(
      () => StubAuthController(SignedIn(Me.fromJson(meJson()))),
    ),
  ],
);

/// [count] expenses on the days of [testMonth], one a day from the 1st.
List<Map<String, Object?>> _many(int count) => [
  for (var i = 0; i < count; i++)
    transactionJson(
      id: 't-${i.toString().padLeft(3, '0')}',
      kind: 'expense',
      accountId: 'acc-checking',
      categoryId: 'cat-groceries',
      amount: 100 + i,
      date: civilDate(testMonth.day(1 + i % 28)),
    ),
];

void main() {
  group('TransactionsApi', () {
    test(
      "list asks for the month's days, the filters and the reader's day",
      () async {
        final server = ProfileServer();
        final api = TransactionsApi(fakeApi(server.adapter).api);

        final page = await api.list(
          const TransactionsQuery(
            month: testMonth,
            accountId: 'acc-card',
            kind: TransactionKind.expense,
          ),
          today: testNow,
        );

        final sent = server.adapter.sent.single;
        expect(sent.path, '/api/v1/transactions');
        expect(sent.query, {
          'from': '2026-11-01',
          'to': '2026-11-30',
          'accountId': 'acc-card',
          'kind': 'expense',
          'asOf': '2026-11-23',
        });
        expect(page.items.map((t) => t.id), ['t-tv-2', 't-dinner']);
        expect(page.nextCursor, isNull);
      },
    );

    test('list goes on from a cursor', () async {
      final server = ProfileServer(transactions: _many(3));
      server.transactions.pageSize = 2;
      final api = TransactionsApi(fakeApi(server.adapter).api);
      const query = TransactionsQuery(month: testMonth);

      final first = await api.list(query);
      final second = await api.list(query, cursor: first.nextCursor);

      expect(first.items.map((t) => t.id), ['t-002', 't-001']);
      expect(first.nextCursor, '2');
      expect(server.adapter.sent.last.query['cursor'], '2');
      expect(second.items.map((t) => t.id), ['t-000']);
      expect(second.nextCursor, isNull);
    });

    test('between reads every page of a stretch of days', () async {
      // 130 expenses in November: two pages of 100.
      final server = ProfileServer(transactions: _many(130));
      final api = TransactionsApi(fakeApi(server.adapter).api);

      final items = await api.between(
        DateTime(2026, 11, 2),
        DateTime(2026, 11, 30),
        today: testNow,
      );

      final sent = server.adapter.sent;
      expect(sent.map((r) => r.query), [
        {
          'from': '2026-11-02',
          'to': '2026-11-30',
          'limit': '100',
          'asOf': '2026-11-23',
        },
        {
          'from': '2026-11-02',
          'to': '2026-11-30',
          'limit': '100',
          'cursor': '100',
          'asOf': '2026-11-23',
        },
      ]);
      // Every day but the 1st (five of the 130 fall on it).
      expect(items, hasLength(125));
      expect(items.first.date.isAfter(items.last.date), isTrue);
    });

    test('create posts the draft and answers the first installment', () async {
      final server = ProfileServer();
      final api = TransactionsApi(fakeApi(server.adapter).api);

      final saved = await api.create(
        TransactionDraft(
          kind: TransactionKind.expense,
          accountId: 'acc-card',
          amount: 10000,
          date: DateTime(2026, 11, 23),
          categoryId: 'cat-leisure',
          installments: 3,
        ),
      );

      final sent = server.adapter.sent.single;
      expect((sent.method, sent.path), ('POST', '/api/v1/transactions'));
      expect((sent.data! as Map)['installments'], 3);
      expect(saved.amount, 3334);
      expect(saved.installment?.number, 1);
      expect(saved.invoiceMonth, const YearMonth(2026, 12));
      expect(
        server.transactions.items
            .where((t) => (t['installment'] as Map?)?['count'] == 3)
            .map((t) => t['invoiceMonth']),
        containsAll(['2026-12', '2027-01', '2027-02']),
      );
    });

    test('update and delete name the scope only beyond this one', () async {
      final server = ProfileServer();
      final api = TransactionsApi(fakeApi(server.adapter).api);

      await api.update('t-dinner', const TransactionChanges(amount: 13000));
      await api.update(
        't-tv-2',
        const TransactionChanges(amount: 13000),
        scope: TransactionScope.future,
      );
      await api.delete('t-tv-1', scope: TransactionScope.all);

      expect(
        server.adapter.sent.map((r) => '${r.method} ${r.path} ${r.query}'),
        [
          'PATCH /api/v1/transactions/t-dinner {}',
          'PATCH /api/v1/transactions/t-tv-2 {scope: future}',
          'DELETE /api/v1/transactions/t-tv-1 {scope: all}',
        ],
      );
      expect(
        server.transactions.items.map((t) => t['id']),
        isNot(contains(startsWith('t-tv'))),
      );
    });

    test('tags lists the tags in use, most used first', () async {
      final server = ProfileServer();
      final api = TransactionsApi(fakeApi(server.adapter).api);
      expect(await api.tags(), [
        (tag: 'casa', count: 2),
        (tag: 'mercado', count: 1),
        (tag: 'trabalho', count: 1),
      ]);
      expect(server.adapter.sent.single.path, '/api/v1/transactions/tags');
    });

    test('an unreadable page is an unexpected answer', () async {
      final server = ProfileServer(
        transactions: [
          {...demoTransactions().first, 'currency': 'GBP'},
        ],
      );
      final api = TransactionsApi(fakeApi(server.adapter).api);
      await expectLater(
        api.list(const TransactionsQuery(month: testMonth)),
        throwsA(isA<UnexpectedApiException>()),
      );
    });
  });

  group('TransactionsFeed', () {
    test('reads more pages, then starts over after a write', () async {
      final server = ProfileServer(transactions: _many(5));
      server.transactions.pageSize = 2;
      final c = _signedIn(server);
      const query = TransactionsQuery(month: testMonth);
      final provider = transactionsFeedProvider(query);
      c.listen(provider, (_, _) {});

      var feed = await c.read(provider.future);
      expect(feed.items, hasLength(2));
      expect(feed.hasMore, isTrue);

      final more = c.read(provider.notifier).loadMore();
      expect(c.read(provider).value!.loadingMore, isTrue);
      // A second ask while one runs reads nothing more.
      await c.read(provider.notifier).loadMore();
      await more;
      feed = c.read(provider).value!;
      expect(feed.items, hasLength(4));
      expect(feed.loadingMore, isFalse);

      await c.read(provider.notifier).loadMore();
      feed = c.read(provider).value!;
      expect(feed.items.map((t) => t.id).toSet(), hasLength(5));
      expect(feed.hasMore, isFalse);
      final reads = server.adapter.sent.length;
      await c.read(provider.notifier).loadMore();
      expect(server.adapter.sent.length, reads);

      c.read(dataRevisionProvider.notifier).bump(DataSet.ledger);
      feed = await c.read(provider.future);
      expect(feed.items, hasLength(2));
    });

    test('a next page that fails keeps the pages read', () async {
      final server = ProfileServer(transactions: _many(3));
      server.transactions.pageSize = 2;
      final c = _signedIn(server);
      const query = TransactionsQuery(month: testMonth);
      final provider = transactionsFeedProvider(query);
      c.listen(provider, (_, _) {});
      await c.read(provider.future);

      server.fail('/api/v1/transactions', Reply.problem(400, 'bad_request'));
      await c.read(provider.notifier).loadMore();
      var feed = c.read(provider).value!;
      expect(feed.items, hasLength(2));
      expect(feed.moreError, isA<ApiProblemException>());

      await c.read(provider.notifier).loadMore();
      feed = c.read(provider).value!;
      expect(feed.items, hasLength(3));
      expect(feed.moreError, isNull);
    });

    test('remembers the account of the last transaction created', () async {
      final c = _signedIn(ProfileServer());
      expect(c.read(lastTransactionAccountProvider), isNull);
      await c
          .read(transactionWritesProvider)
          .create(
            TransactionDraft(
              kind: TransactionKind.income,
              accountId: 'acc-savings',
              amount: 100,
              date: testNow,
              categoryId: 'cat-salary',
            ),
          );
      expect(c.read(lastTransactionAccountProvider), 'acc-savings');
    });
  });
}
