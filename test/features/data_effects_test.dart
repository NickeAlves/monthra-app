import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/app/overrides.dart';
import 'package:monthra/core/dates/clock.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/core/network/api_providers.dart';
import 'package:monthra/core/network/session_refresher.dart';
import 'package:monthra/core/security/token_store.dart';
import 'package:monthra/features/accounts/application/accounts_provider.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/auth/application/auth_controller.dart';
import 'package:monthra/features/auth/application/auth_state.dart';
import 'package:monthra/features/auth/data/models/me.dart';
import 'package:monthra/features/budgets/application/budgets_providers.dart';
import 'package:monthra/features/budgets/data/models/budget.dart';
import 'package:monthra/features/categories/application/categories_provider.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/dashboard/application/dashboard_providers.dart';
import 'package:monthra/features/investments/application/investments_providers.dart';
import 'package:monthra/features/investments/data/models/investment.dart';
import 'package:monthra/features/investments/data/models/investment_drafts.dart';
import 'package:monthra/features/recurrences/application/recurrences_providers.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/settings/preferences/data/preferences_store.dart';
import 'package:monthra/features/transactions/application/transactions_providers.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/domain/transactions_query.dart';

import '../helpers/app.dart';
import '../helpers/auth_fixtures.dart';
import '../helpers/budget_store.dart';
import '../helpers/fake_api.dart';
import '../helpers/finance_fixtures.dart';
import '../helpers/investment_store.dart';
import '../helpers/profile_server.dart';
import '../helpers/stub_auth.dart';

/// What a write makes the app read again, with every reader of financial
/// data held: the reference for the sets each `*Writes` method passes to
/// `DataRevision.bump`. A new write or reader gets its row here.
///
/// The effects are the server's (monthra-server `internal/usecase/`).

/// The answers the app holds, one per kind of request.
enum Read {
  accounts,
  balances,
  invoices,
  list,
  tags,
  comingUp,
  recurrences,
  projected,
  summary,
  budgets,
  categories,
  portfolio,
  movements;

  static Read of(SentRequest r) {
    final path = r.path.substring('/api/v1/'.length);
    return switch (path.split('/')) {
      ['accounts'] => accounts,
      ['accounts', _] => balances,
      ['accounts', _, 'invoices'] => invoices,
      // The dashboard's "Coming up" reads pages of 100.
      ['transactions'] when r.query['limit'] == '100' => comingUp,
      ['transactions'] => list,
      ['transactions', 'tags'] => tags,
      ['recurrences'] => recurrences,
      ['recurrences', 'upcoming'] => projected,
      ['dashboard', 'summary'] => summary,
      ['budgets'] => budgets,
      ['categories'] => categories,
      ['investments'] => portfolio,
      ['investments', _, 'movements'] => movements,
      _ => throw StateError('unexpected read: $path'),
    };
  }
}

const Set<Read> _transactions = {Read.list, Read.tags, Read.comingUp};

/// "Coming up" joins what is recorded with what is projected.
const Set<Read> _recurrences = {
  Read.recurrences,
  Read.projected,
  Read.comingUp,
};
const Set<Read> _investments = {Read.portfolio, Read.movements};
const Set<Read> _ledger = {
  Read.accounts,
  Read.balances,
  Read.invoices,
  ..._transactions,
  Read.summary,
  Read.budgets,
};

final List<ProviderListenable<AsyncValue<Object?>>> _readers = [
  accountsProvider,
  statementBalancesProvider('acc-checking', testMonth),
  invoicesProvider('acc-card', testMonth, demoOpenInvoice),
  transactionsFeedProvider(const TransactionsQuery(month: testMonth)),
  scheduledEntriesProvider(const TransactionsQuery(month: testMonth)),
  transactionTagsProvider,
  upcomingEntriesProvider,
  recurrencesProvider,
  upcomingOccurrencesProvider(30),
  dashboardSummaryProvider(testMonth),
  budgetMonthProvider(testMonth),
  categoriesProvider,
  portfolioProvider,
  movementsFeedProvider('inv-petr', null),
];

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

/// Holds every reader and waits until none is loading.
Future<List<ProviderSubscription<AsyncValue<Object?>>>> _hold(
  ProviderContainer c,
) async {
  final held = [for (final p in _readers) c.listen(p, (_, _) {})];
  await _settle(held);
  return held;
}

/// Waits until every reader held has its answer and stays so.
Future<void> _settle(
  List<ProviderSubscription<AsyncValue<Object?>>> held,
) async {
  for (var quiet = 0; quiet < 10;) {
    await Future<void>.delayed(Duration.zero);
    quiet = held.any((s) => s.read().isLoading) ? 0 : quiet + 1;
  }
}

Movement _movement(String id) => Movement.fromJson(
  demoPortfolio().movements.firstWhere((m) => m['id'] == id),
);

MovementDraft _newMovement(MovementType type) => MovementDraft(
  type: type,
  mode: InvestmentMode.value,
  values: MovementValues(
    date: testNow,
    amount: 1000,
    categoryId: 'cat-side_income',
  ),
);

TransactionDraft _expense() => TransactionDraft(
  kind: TransactionKind.expense,
  accountId: 'acc-checking',
  amount: 12300,
  date: testNow,
  categoryId: 'cat-dining',
  tags: const ['novo'],
);

RecurrenceDraft _monthly() => RecurrenceDraft(
  kind: TransactionKind.expense,
  accountId: 'acc-checking',
  amount: 5000,
  startDate: testNow,
  frequency: RecurrenceFrequency.monthly,
  categoryId: 'cat-dining',
);

typedef _Write = Future<void> Function(ProviderContainer c);

final Map<String, (_Write, Set<Read>)> _writes = {
  // Categories.
  'category: create': (
    (c) => c
        .read(categoryWritesProvider)
        .create(
          const CategoryDraft(
            name: 'Pets',
            kind: CategoryKind.expense,
            icon: 'tag',
            color: '#1E6B52',
          ),
        ),
    {Read.categories},
  ),
  'category: rename, icon and color': (
    (c) => c
        .read(categoryWritesProvider)
        .update(
          'cat-dining',
          const CategoryChanges(name: 'Bares', icon: 'tag', color: '#1E6B52'),
        ),
    {Read.categories},
  ),
  'category: delete': (
    (c) => c.read(categoryWritesProvider).delete('cat-dining'),
    {Read.categories, Read.budgets},
  ),
  'category: delete, its records moved': (
    (c) => c
        .read(categoryWritesProvider)
        .delete('cat-leisure', reassignTo: 'cat-groceries'),
    {
      Read.categories,
      ..._transactions,
      ..._recurrences,
      Read.summary,
      Read.budgets,
      ..._investments,
    },
  ),

  // Accounts.
  'account: create': (
    (c) => c
        .read(accountWritesProvider)
        .create(
          const AccountDraft(
            name: 'Nova',
            type: AccountType.cash,
            currency: Currency.brl,
            initialBalance: 1000,
          ),
        ),
    {Read.accounts, Read.summary},
  ),
  'account: rename': (
    (c) => c
        .read(accountWritesProvider)
        .update('acc-checking', const AccountChanges(name: 'Outro')),
    {Read.accounts},
  ),
  'account: archive': (
    (c) => c.read(accountWritesProvider).archive('acc-usd', archived: true),
    {Read.accounts},
  ),
  'account: initial balance': (
    (c) => c
        .read(accountWritesProvider)
        .update('acc-checking', const AccountChanges(initialBalance: 777)),
    {Read.accounts, Read.balances, Read.invoices, Read.summary},
  ),
  'account: card': (
    (c) => c
        .read(accountWritesProvider)
        .update(
          'acc-card',
          const AccountChanges(card: CardSettings(closingDay: 5, dueDay: 12)),
        ),
    {Read.accounts, Read.invoices, ..._recurrences},
  ),
  'account: delete': (
    (c) => c.read(accountWritesProvider).delete('acc-old'),
    {Read.accounts, Read.summary, ..._investments},
  ),

  // Transactions.
  'transaction: create': (
    (c) => c.read(transactionWritesProvider).create(_expense()),
    _ledger,
  ),
  'transaction: amount': (
    (c) => c
        .read(transactionWritesProvider)
        .update('t-market', const TransactionChanges(amount: 100)),
    _ledger,
  ),
  'transaction: description and tags': (
    (c) => c
        .read(transactionWritesProvider)
        .update(
          't-market',
          const TransactionChanges(description: 'Feira', tags: ['feira']),
        ),
    _transactions,
  ),
  'transaction: category': (
    (c) => c
        .read(transactionWritesProvider)
        .update(
          't-market',
          const TransactionChanges(categoryId: 'cat-dining', tags: []),
        ),
    {..._transactions, Read.summary, Read.budgets},
  ),
  'transaction: amount, the whole series': (
    (c) => c
        .read(transactionWritesProvider)
        .update(
          't-stream',
          const TransactionChanges(amount: 4990),
          scope: TransactionScope.all,
        ),
    {..._ledger, ..._recurrences},
  ),
  'transaction: description, the whole series': (
    (c) => c
        .read(transactionWritesProvider)
        .update(
          't-stream',
          const TransactionChanges(description: 'Filmes'),
          scope: TransactionScope.all,
        ),
    {..._transactions, ..._recurrences},
  ),
  'transaction: delete': (
    (c) => c.read(transactionWritesProvider).delete('t-market'),
    _ledger,
  ),
  'transaction: delete, the ones after too': (
    (c) => c
        .read(transactionWritesProvider)
        .delete('t-stream', scope: TransactionScope.future),
    {..._ledger, ..._recurrences},
  ),

  // Recurrences.
  'recurrence: create': (
    (c) => c.read(recurrenceWritesProvider).create(_monthly()),
    {..._ledger, ..._recurrences},
  ),
  'recurrence: amount': (
    (c) => c
        .read(recurrenceWritesProvider)
        .update('r-stream', const RecurrenceChanges(amount: 4990)),
    {..._ledger, ..._recurrences},
  ),
  'recurrence: end': (
    (c) => c.read(recurrenceWritesProvider).stop('r-stream'),
    {..._ledger, ..._recurrences},
  ),
  'recurrence: description and tags': (
    (c) => c
        .read(recurrenceWritesProvider)
        .update(
          'r-stream',
          const RecurrenceChanges(description: 'Filmes', tags: ['tv']),
        ),
    _recurrences,
  ),
  'recurrence: delete': (
    (c) => c.read(recurrenceWritesProvider).delete('r-savings'),
    {..._recurrences, Read.summary, Read.budgets},
  ),

  // Budgets.
  'budget: create': (
    (c) => c
        .read(budgetWritesProvider)
        .create(
          const BudgetDraft(
            categoryId: 'cat-health',
            month: testMonth,
            currency: Currency.brl,
            limit: 20000,
          ),
        ),
    {Read.budgets},
  ),
  'budget: limit': (
    (c) => c
        .read(budgetWritesProvider)
        .update('b-dining', const BudgetChanges(limit: 99000)),
    {Read.budgets},
  ),
  'budget: delete': (
    (c) => c.read(budgetWritesProvider).delete('b-dining'),
    {Read.budgets},
  ),
  'budget: changed elsewhere': (
    (c) async => c.read(budgetWritesProvider).refresh(),
    {Read.budgets, Read.categories},
  ),

  // Investments.
  'investment: create': (
    (c) => c
        .read(investmentWritesProvider)
        .create(
          const InvestmentDraft(
            name: 'Tesouro',
            type: InvestmentType.fixedIncome,
            mode: InvestmentMode.value,
            currency: Currency.brl,
          ),
        ),
    _investments,
  ),
  'investment: rename': (
    (c) => c
        .read(investmentWritesProvider)
        .update('inv-cdb', const InvestmentChanges(name: 'CDB 2')),
    _investments,
  ),
  'investment: delete': (
    (c) => c.read(investmentWritesProvider).delete('inv-cdb'),
    {..._investments, Read.summary},
  ),
  'movement: a buy': (
    (c) => c
        .read(investmentWritesProvider)
        .createMovement('inv-cdb', _newMovement(MovementType.buy)),
    _investments,
  ),
  'movement: a payout': (
    (c) => c
        .read(investmentWritesProvider)
        .createMovement('inv-cdb', _newMovement(MovementType.income)),
    {..._investments, Read.summary},
  ),
  'movement: a payout changed': (
    (c) => c
        .read(investmentWritesProvider)
        .updateMovement(
          'inv-petr',
          'mov-4',
          const MovementChanges({'amount': 9999}),
        ),
    {..._investments, Read.summary},
  ),
  'movement: a quote deleted': (
    (c) => c
        .read(investmentWritesProvider)
        .deleteMovement('inv-petr', _movement('mov-5')),
    _investments,
  ),
  'movement: a payout deleted': (
    (c) => c
        .read(investmentWritesProvider)
        .deleteMovement('inv-petr', _movement('mov-4')),
    {..._investments, Read.summary},
  ),
  'investment: changed elsewhere': (
    (c) async => c.read(investmentWritesProvider).refresh(),
    {..._investments, Read.summary},
  ),
};

void main() {
  for (final MapEntry(key: name, value: (write, reads)) in _writes.entries) {
    test(name, () async {
      final server = ProfileServer(
        budgets: demoBudgets(),
        portfolio: demoPortfolio(),
      );
      final c = _signedIn(server);
      final held = await _hold(c);
      server.adapter.sent.clear();

      await write(c);
      await _settle(held);

      final sent = server.adapter.sent.where((r) => r.method == 'GET');
      expect({for (final r in sent) Read.of(r)}, reads);

      // Nothing held is stale: someone who opens the app now reads the
      // same. (The fake's summary and account balances do not follow the
      // transactions: for those the reads above are the check.)
      final fresh = await _hold(_signedIn(server));
      for (final (i, reader) in held.indexed) {
        expect(
          reader.read().requireValue,
          fresh[i].read().requireValue,
          reason: '${_readers[i]}',
        );
      }
    });
  }
}
