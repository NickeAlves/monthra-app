import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/core/money/money_format.dart';
import 'package:monthra/core/security/token_store.dart';
import 'package:monthra/features/budgets/presentation/budgets_page.dart';
import 'package:monthra/features/budgets/presentation/widgets/budget_row.dart';
import 'package:monthra/features/dashboard/presentation/dashboard_page.dart';
import 'package:monthra/features/dashboard/presentation/widgets/budget_alerts_section.dart';
import 'package:monthra/features/dashboard/presentation/widgets/category_card.dart';
import 'package:monthra/features/dashboard/presentation/widgets/dashboard_skeleton.dart';
import 'package:monthra/features/dashboard/presentation/widgets/kpi_tiles.dart';
import 'package:monthra/features/dashboard/presentation/widgets/upcoming_section.dart';
import 'package:monthra/features/settings/preferences/data/preferences_store.dart';
import 'package:monthra/features/settings/preferences/domain/app_locale.dart';
import 'package:monthra/features/settings/preferences/domain/app_preferences.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_row.dart';
import 'package:monthra/l10n/generated/app_localizations_pt.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/app.dart';
import '../../helpers/auth_fixtures.dart';
import '../../helpers/budget_store.dart';
import '../../helpers/fake_api.dart';
import '../../helpers/finance_fixtures.dart';
import '../../helpers/frame.dart';
import '../../helpers/profile_server.dart';
import '../../helpers/transaction_store.dart';
import '../settings/security_test_helpers.dart' show expectGuidelines;
import '../transactions/transactions_test_helpers.dart' show sentTo;

final pt = AppLocalizationsPt();
const ptBR = Locale('pt', 'BR');

String brl(int minor, [MoneySign sign = MoneySign.auto]) =>
    MoneyFormat.format(minor, Currency.brl, ptBR, sign: sign);

const desktop = Size(1280, 900);
const phone = Size(390, 844);

/// The app signed in at [location] on a [size] window, in pt-BR with motion
/// off, with [server] (the demo data by default) answering.
Future<ProfileServer> pumpDashboard(
  WidgetTester tester, {
  ProfileServer? server,
  String? location,
  Size size = desktop,
  bool settle = true,
}) async {
  final api = server ?? ProfileServer();
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.reduceMotion();
  await tester.pumpMonthraApp(
    api: api.adapter,
    tokens: MemoryTokenStore(savedTokens),
    location: location,
    // The profile's language from the first frame, as a device that signed
    // in before keeps it.
    store: MemoryPreferencesStore(const AppPreferences(locale: AppLocale.ptBr)),
  );
  if (settle) await tester.settle();
  return api;
}

Iterable<Map<String, String>> summaryQueries(ProfileServer server) => server
    .adapter
    .sent
    .where((r) => r.path == '/api/v1/dashboard/summary')
    .map((r) => r.query);

/// The months whose budgets were read, in order.
Iterable<String?> budgetMonths(ProfileServer server) => server.adapter.sent
    .where((r) => r.path == '/api/v1/budgets')
    .map((r) => r.query['month']);

/// [finder] within the primary currency's figures.
Finder inFigures(Finder finder) =>
    find.descendant(of: find.byType(KpiTiles).first, matching: finder);

/// The icon button labeled [label] (a ShadIconButton holds a ShadButton).
Finder button(String label) => find
    .ancestor(
      of: find.bySemanticsLabel(label),
      matching: find.byType(ShadIconButton),
    )
    .first;

extension on WidgetTester {
  /// Settles, then lets the calls a last frame started finish: dio runs on
  /// timers, and with motion off no frame follows the build that starts a
  /// month's reads, so `pumpAndSettle` alone stops before they land.
  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await pumpAndSettle();
      await pump(Duration.zero);
    }
  }

  /// Lets the calls under way finish while a gate holds another one.
  Future<void> settleHeld() async {
    for (var i = 0; i < 20; i++) {
      await pump(const Duration(milliseconds: 10));
    }
  }

  Future<void> tapLabel(String label) async {
    await ensureVisible(find.bySemanticsLabel(label).first);
    await tap(find.bySemanticsLabel(label).first);
    await settle();
  }
}

void main() {
  testWidgets("opens on the device's month with its figures", (tester) async {
    final server = await pumpDashboard(tester);

    expect(find.byType(DashboardPage), findsOneWidget);
    expect(find.text(pt.dashboardGreeting('Ana')), findsOneWidget);
    expect(find.text('Novembro de 2026'), findsOneWidget);
    expect(summaryQueries(server).single, {
      'month': '2026-11',
      'asOf': '2026-11-23',
    });
    expect(
      server.adapter.sent.firstWhere((r) => r.path == '/api/v1/accounts').query,
      {'includeArchived': 'true', 'asOf': '2026-11-23'},
    );

    // The four figures in reais (the salary also comes up next month).
    expect(find.text(brl(demoNetWorth)), findsOneWidget);
    expect(inFigures(find.text(brl(850000, MoneySign.always))), findsOne);
    expect(find.text(brl(-412345, MoneySign.always)), findsOneWidget);
    expect(find.text(brl(850000 - 412345, MoneySign.always)), findsOneWidget);
    expect(find.text(pt.dashboardScheduled(brl(15990))), findsOneWidget);
    // Income in reais and both flows in dollars.
    expect(find.text(pt.dashboardNothingScheduled), findsNWidgets(3));
    expect(
      find.text(pt.dashboardBalanceOn('23 de nov. de 2026')),
      findsWidgets,
    );

    // The split by category, with the smallest two together.
    expect(find.text('Moradia'), findsOneWidget);
    expect(find.text(pt.dashboardOtherCategories), findsOneWidget);
    expect(find.text('Lazer'), findsNothing);
    expect(find.text(pt.dashboardEntries(9)), findsOneWidget);

    // The open accounts in reais; the empty archived one stays out.
    expect(find.text('Banco Azul'), findsOneWidget);
    expect(find.text('Cartão Roxo'), findsOneWidget);
    expect(find.text(brl(-85089)), findsOneWidget);
    expect(find.text('Carteira antiga'), findsNothing);
    expect(find.byType(MonthraBarChart), findsOneWidget);
    expect(find.byType(MonthraLineChart), findsOneWidget);
  });

  testWidgets('the other currencies follow, compact and without charts', (
    tester,
  ) async {
    await pumpDashboard(tester);

    expect(find.text(pt.currencyUsd), findsOneWidget);
    expect(find.text(pt.currencyBrl), findsNothing);
    expect(find.text('Conta em dólar'), findsOneWidget);
    expect(
      find.text(MoneyFormat.format(118000, Currency.usd, ptBR)),
      findsWidgets,
    );
    expect(find.byType(MonthraDonutChart), findsOneWidget);
    // Above the dollars' block: the reais come first (the preferred).
    expect(
      tester.getTopLeft(find.text(brl(demoNetWorth))).dy,
      lessThan(tester.getTopLeft(find.text(pt.currencyUsd)).dy),
    );
  });

  testWidgets('the preferred currency leads when there is one', (tester) async {
    await pumpDashboard(
      tester,
      server: ProfileServer(me: meJson(currency: 'USD')),
    );
    expect(find.text(pt.currencyBrl), findsOneWidget);
    expect(find.text(pt.currencyUsd), findsNothing);
  });

  testWidgets('a preferred currency with no account leaves the first one', (
    tester,
  ) async {
    await pumpDashboard(
      tester,
      server: ProfileServer(me: meJson(currency: 'EUR')),
    );
    expect(find.text(pt.currencyUsd), findsOneWidget);
    expect(find.text(pt.currencyEur), findsNothing);
  });

  testWidgets('the category card switches to income', (tester) async {
    await pumpDashboard(tester);
    Finder inCategories(String text) => find.descendant(
      of: find.byType(CategoryCard),
      matching: find.text(text),
    );
    expect(inCategories('Salário'), findsNothing);

    await tester.tapLabel(pt.dashboardIncome);

    expect(inCategories('Salário'), findsOneWidget);
    expect(inCategories('Moradia'), findsNothing);
  });

  testWidgets('loads behind a skeleton, read once', (tester) async {
    final server = ProfileServer();
    final gate = server.holdSummary();
    await pumpDashboard(tester, server: server, settle: false);
    await tester.pumpUntilFound(find.byType(DashboardSkeleton));

    expect(find.bySemanticsLabel(pt.dashboardLoading), findsOneWidget);
    expect(find.text(brl(demoNetWorth)), findsNothing);

    gate.complete();
    await tester.settle();
    expect(find.byType(DashboardSkeleton), findsNothing);
    expect(find.text(brl(demoNetWorth)), findsOneWidget);
  });

  testWidgets('every read starts at once, without waiting for the figures', (
    tester,
  ) async {
    final server = ProfileServer();
    final gate = server.holdSummary();
    await pumpDashboard(tester, server: server, settle: false);
    await tester.pumpUntilFound(find.byType(DashboardSkeleton));
    await tester.settleHeld();

    expect(find.byType(DashboardSkeleton), findsOneWidget);
    expect(server.adapter.paths, containsAll(dashboardReads));

    gate.complete();
    await tester.settle();
    // The sections found their reads done: nothing went twice.
    expect(find.byType(UpcomingSection), findsOneWidget);
    expect(
      server.adapter.paths.where(dashboardReads.contains),
      unorderedEquals(dashboardReads),
    );
  });

  testWidgets("another month's budgets start with its summary", (tester) async {
    final server = await pumpDashboard(tester);
    final gate = server.holdSummary();

    await tester.tap(button(pt.dashboardPreviousMonth));
    await tester.settleHeld();

    expect(find.bySemanticsLabel(pt.dashboardLoading), findsOneWidget);
    expect(summaryQueries(server).last['month'], '2026-10');
    expect(budgetMonths(server), ['2026-11', '2026-10']);

    gate.complete();
    await tester.settle();
    expect(find.bySemanticsLabel(pt.dashboardLoading), findsNothing);
    expect(budgetMonths(server), ['2026-11', '2026-10']);
    expect(server.adapter.count('GET', '/api/v1/transactions'), 1);
    expect(server.adapter.count('GET', '/api/v1/recurrences/upcoming'), 1);
  });

  testWidgets('another month reads its budgets, not what comes next', (
    tester,
  ) async {
    final server = await pumpDashboard(
      tester,
      location: '/dashboard?month=2026-03',
    );
    expect(budgetMonths(server), ['2026-03']);
    expect(server.adapter.count('GET', '/api/v1/transactions'), 0);
    expect(server.adapter.count('GET', '/api/v1/recurrences/upcoming'), 0);
  });

  testWidgets('sections that fail before the figures do not hold them', (
    tester,
  ) async {
    final server = ProfileServer()
      ..fail('/api/v1/recurrences/upcoming', Reply.problem(500, 'internal'))
      ..fail('/api/v1/budgets', Reply.problem(500, 'internal'));
    final gate = server.holdSummary();
    await pumpDashboard(tester, server: server, settle: false);
    await tester.pumpUntilFound(find.byType(DashboardSkeleton));
    await tester.settleHeld();
    expect(server.adapter.count('GET', '/api/v1/budgets'), 1);
    expect(find.byType(ErrorState), findsNothing);

    gate.complete();
    await tester.settle();
    expect(find.text(brl(demoNetWorth)), findsOneWidget);
    expect(find.text(pt.dashboardLoadError), findsNothing);
    expect(find.text(pt.dashboardUpcomingLoadError), findsOneWidget);
    expect(find.text(pt.dashboardBudgetsTitle), findsNothing);
  });

  testWidgets('a failed load offers to try again', (tester) async {
    final server = ProfileServer()
      ..fail(
        '/api/v1/dashboard/summary',
        Reply.problem(422, 'validation_failed'),
      );
    await pumpDashboard(tester, server: server);

    expect(find.text(pt.dashboardLoadError), findsOneWidget);
    expect(find.text(pt.errorCheckFields), findsOneWidget);

    await tester.tap(find.text(pt.appRetry));
    await tester.settle();
    expect(find.text(pt.dashboardLoadError), findsNothing);
    expect(find.text(brl(demoNetWorth)), findsOneWidget);
  });

  testWidgets('no account yet: a message, no figures', (tester) async {
    await pumpDashboard(
      tester,
      server: ProfileServer(summaryFor: emptySummary, accounts: const []),
    );
    expect(find.text(pt.dashboardEmptyTitle), findsOneWidget);
    expect(find.text(pt.dashboardEmptyMessage), findsOneWidget);
    expect(find.byType(MonthraBarChart), findsNothing);
  });

  testWidgets('no account yet: creating one shows the month', (tester) async {
    final server = ProfileServer(summaryFor: emptySummary, accounts: const []);
    await pumpDashboard(tester, server: server);
    final summaries = summaryQueries(server).length;
    await tester.tapLabel(pt.accountsCreateFirst);
    expect(find.text(pt.accountFormNewDescription), findsOneWidget);

    // The server now has an account and a month to show.
    server.summaryFor = demoSummary;
    final field = find.descendant(
      of: find.ancestor(
        of: find.text(pt.accountFormName),
        matching: find.byType(ShadInputFormField),
      ),
      matching: find.byType(EditableText),
    );
    await tester.enterText(field, 'Banco Azul');
    // The empty state behind the form reads the same.
    await tester.tap(find.text(pt.accountFormCreate).last);
    await tester.settle();

    expect(server.accounts, hasLength(1));
    expect(find.text(pt.accountFormNewDescription), findsNothing);
    expect(find.text(pt.accountFormCreated), findsOneWidget);
    // Still on the dashboard, read again.
    expect(tester.appLocation.path, '/dashboard');
    expect(summaryQueries(server).length, greaterThan(summaries));
    expect(find.text(pt.dashboardEmptyTitle), findsNothing);
  });

  testWidgets('an account of the list opens its page', (tester) async {
    await pumpDashboard(tester);
    await tester.ensureVisible(find.text('Reserva'));
    await tester.tap(find.text('Reserva'));
    await tester.settle();
    expect(tester.appLocation.path, '/accounts/acc-savings');
  });

  testWidgets('moves month by month in the address', (tester) async {
    final server = await pumpDashboard(tester);
    expect(find.text(pt.dashboardThisMonth), findsNothing);

    await tester.tapLabel(pt.dashboardPreviousMonth);
    expect(tester.appLocation.toString(), '/dashboard?month=2026-10');
    expect(find.text('Outubro de 2026'), findsOneWidget);
    expect(summaryQueries(server).last, {
      'month': '2026-10',
      'asOf': '2026-11-23',
    });

    await tester.tapLabel(pt.dashboardNextMonth);
    await tester.tapLabel(pt.dashboardNextMonth);
    expect(tester.appLocation.toString(), '/dashboard?month=2026-12');
    // A month to come: no net worth past today, the balance of today.
    expect(find.text(brl(demoNetWorth)), findsOneWidget);

    await tester.tap(find.text(pt.dashboardThisMonth));
    await tester.settle();
    expect(tester.appLocation.toString(), '/dashboard');
    expect(find.text('Novembro de 2026'), findsOneWidget);
  });

  testWidgets('a link opens its month; a wrong one the current month', (
    tester,
  ) async {
    final server = await pumpDashboard(
      tester,
      location: '/dashboard?month=2026-03',
    );
    expect(find.text('Março de 2026'), findsOneWidget);
    expect(summaryQueries(server).single['month'], '2026-03');
    expect(find.text(pt.dashboardThisMonth), findsOneWidget);
  });

  testWidgets('the root opens the dashboard and keeps the month', (
    tester,
  ) async {
    await pumpDashboard(tester, location: '/?month=2026-03');
    expect(tester.appLocation.toString(), '/dashboard?month=2026-03');
    expect(find.text('Março de 2026'), findsOneWidget);
  });

  testWidgets('an address with a month the API refuses shows this month', (
    tester,
  ) async {
    final server = await pumpDashboard(
      tester,
      location: '/dashboard?month=2026-13',
    );
    expect(find.text('Novembro de 2026'), findsOneWidget);
    expect(summaryQueries(server).single['month'], '2026-11');
  });

  testWidgets('the oldest month the API takes has no month before', (
    tester,
  ) async {
    await pumpDashboard(tester, location: '/dashboard?month=1900-01');
    final previous = tester.widget<ShadIconButton>(
      button(pt.dashboardPreviousMonth),
    );
    expect(previous.onPressed, isNull);
  });

  testWidgets('refresh reads the summary, accounts and categories again', (
    tester,
  ) async {
    final server = await pumpDashboard(tester);
    expect(withoutDashboardReads(server.adapter.paths), ['GET /api/v1/me']);

    await tester.tapLabel(pt.dashboardRefresh);

    expect(server.adapter.count('GET', '/api/v1/dashboard/summary'), 2);
    expect(server.adapter.count('GET', '/api/v1/accounts'), 2);
    expect(server.adapter.count('GET', '/api/v1/categories'), 2);
    // What comes next and the budgets too.
    expect(server.adapter.count('GET', '/api/v1/transactions'), 2);
    expect(server.adapter.count('GET', '/api/v1/recurrences/upcoming'), 2);
    expect(server.adapter.count('GET', '/api/v1/budgets'), 2);
  });

  testWidgets('the refresh button spins while the dashboard reads again', (
    tester,
  ) async {
    final server = await pumpDashboard(tester);
    expect(find.byType(ButtonSpinner), findsNothing);
    final gate = server.holdSummary();

    await tester.tapLabel(pt.dashboardRefresh);
    expect(
      find.descendant(
        of: find.byType(ShadIconButton),
        matching: find.byType(ButtonSpinner),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(LucideIcons.refreshCw300), findsNothing);
    expect(
      find.bySemanticsLabel(
        RegExp('^${pt.dashboardRefresh}\n${pt.appLoading}'),
      ),
      findsOneWidget,
    );

    gate.complete();
    await tester.settle();
    expect(find.byType(ButtonSpinner), findsNothing);
    expect(find.byIcon(LucideIcons.refreshCw300), findsOneWidget);
  });

  testWidgets('a refresh that fails keeps the figures and says so', (
    tester,
  ) async {
    final server = await pumpDashboard(tester);
    server.fail(
      '/api/v1/dashboard/summary',
      Reply.problem(422, 'validation_failed'),
    );

    await tester.tapLabel(pt.dashboardRefresh);

    expect(find.text(brl(demoNetWorth)), findsOneWidget);
    expect(find.text(pt.dashboardLoadError), findsOneWidget);
    expect(find.text(pt.appRetry), findsNothing);
  });

  testWidgets('the month shown stays, dimmed, while the next one loads', (
    tester,
  ) async {
    final server = await pumpDashboard(tester);
    final gate = server.holdSummary();

    await tester.tap(button(pt.dashboardPreviousMonth));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(Skeleton), findsNothing);
    expect(find.text(brl(demoNetWorth)), findsOneWidget);
    expect(find.bySemanticsLabel(pt.dashboardLoading), findsOneWidget);

    gate.complete();
    await tester.settle();
    expect(find.bySemanticsLabel(pt.dashboardLoading), findsNothing);
    expect(find.text('Outubro de 2026'), findsOneWidget);
  });

  testWidgets('a phone stacks the cards', (tester) async {
    await pumpDashboard(tester, size: phone);
    expect(tester.takeException(), isNull);
    final category = tester.getTopLeft(find.text(pt.dashboardByCategory));
    final cashFlow = tester.getTopLeft(find.text(pt.dashboardCashFlow));
    expect(category.dx, cashFlow.dx);
    expect(category.dy, lessThan(cashFlow.dy));
  });

  for (final (name, size) in [
    ('phone', phone),
    ('tablet', const Size(800, 1100)),
    ('desktop', desktop),
  ]) {
    testWidgets('meets the tap target and label guidelines on a $name', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      // With budgets at risk, so their section is checked too.
      await pumpDashboard(
        tester,
        server: ProfileServer(budgets: demoBudgets()),
        size: size,
      );
      expect(find.byType(BudgetAlertsSection), findsOneWidget);
      await expectGuidelines(tester, phone: name != 'desktop');
      semantics.dispose();
    });
  }

  test('the address of a month', () {
    const now = YearMonth(2026, 11);
    expect(DashboardPage.location(now, now), '/dashboard');
    expect(
      DashboardPage.location(const YearMonth(2026, 3), now),
      '/dashboard?month=2026-03',
    );
    expect(
      DashboardPage.monthOf(Uri.parse('/dashboard?month=2026-03')),
      const YearMonth(2026, 3),
    );
    expect(DashboardPage.monthOf(Uri.parse('/dashboard')), isNull);
  });

  group('coming up', () {
    Finder inSection(Finder finder) =>
        find.descendant(of: find.byType(UpcomingSection), matching: finder);

    testWidgets("lists the next days' first entries, both kinds", (
      tester,
    ) async {
      final server = await pumpDashboard(tester, size: const Size(1280, 2400));
      expect(find.text(pt.dashboardUpcomingTitle), findsOneWidget);
      expect(find.text(pt.dashboardUpcomingDescription(30)), findsOneWidget);
      // The 30 days after today, recorded and projected.
      expect(sentTo(server, 'GET', '/api/v1/transactions').single.query, {
        'from': '2026-11-24',
        'to': '2026-12-23',
        'limit': '100',
        'asOf': '2026-11-23',
      });
      expect(
        sentTo(server, 'GET', '/api/v1/recurrences/upcoming').single.query,
        {'from': '2026-11-24', 'to': '2026-12-23', 'asOf': '2026-11-23'},
      );

      // Friday's transfer, the gym fee dated the 28th, the course, the next
      // transfer and the salary; the rent on the 10th waits.
      final rows = tester.widgetList<TransactionRow>(
        inSection(find.byType(TransactionRow)),
      );
      expect(
        [for (final r in rows) (r.transaction.id, r.projected)],
        [
          ('upcoming:r-savings:2026-11-27', true),
          ('t-gym', false),
          ('upcoming:r-course:2026-12-01', true),
          ('upcoming:r-savings:2026-12-04', true),
          ('upcoming:r-salary:2026-12-05', true),
        ],
      );
      expect(inSection(find.text(pt.transactionsScheduled)), findsOneWidget);
      expect(inSection(find.text(pt.recurrencesProjected)), findsNWidgets(4));
      expect(inSection(find.text('Aluguel')), findsNothing);
      // Under small day headings.
      expect(inSection(find.text('Sex., 27 de nov.')), findsOneWidget);
    });

    testWidgets('only on the current month', (tester) async {
      final server = await pumpDashboard(
        tester,
        location: '/dashboard?month=2026-10',
      );
      expect(find.text(pt.dashboardUpcomingTitle), findsNothing);
      expect(sentTo(server, 'GET', '/api/v1/recurrences/upcoming'), isEmpty);
    });

    testWidgets('a projected row opens its recurrence', (tester) async {
      await pumpDashboard(tester, size: const Size(1280, 2400));
      await tester.tap(inSection(find.text('Salário')));
      await tester.settle();
      expect(tester.appLocation.toString(), '/recurrences/r-salary');
    });

    testWidgets('"See all" opens the transactions', (tester) async {
      await pumpDashboard(tester, size: const Size(1280, 2400));
      await tester.tap(find.text(pt.dashboardUpcomingSeeAll));
      await tester.settle();
      expect(tester.appLocation.toString(), '/transactions');
    });

    testWidgets('nothing ahead says so', (tester) async {
      await pumpDashboard(
        tester,
        server: ProfileServer(
          recurrences: [],
          transactions: [
            for (final t in demoTransactions())
              if ((t['date']! as String).compareTo('2026-11-23') <= 0) t,
          ],
        ),
        size: const Size(1280, 2400),
      );
      expect(find.text(pt.dashboardUpcomingEmpty(30)), findsOneWidget);
    });

    testWidgets('a failure stays in the section, with a retry', (tester) async {
      final server = ProfileServer()
        ..fail('/api/v1/recurrences/upcoming', Reply.problem(500, 'internal'));
      await pumpDashboard(tester, server: server, size: const Size(1280, 2400));
      expect(find.text(pt.dashboardUpcomingLoadError), findsOneWidget);
      // The rest of the dashboard is there.
      expect(find.text(brl(demoNetWorth)), findsOneWidget);

      await tester.tap(inSection(find.text(pt.appRetry)));
      await tester.settle();
      expect(inSection(find.text('Salário')), findsOneWidget);
    });

    testWidgets('a skeleton while it loads', (tester) async {
      final server = ProfileServer();
      final gate = server.recurrences.holdUpcoming();
      await pumpDashboard(tester, server: server, settle: false);
      await tester.settle();
      expect(
        find.bySemanticsLabel(pt.dashboardUpcomingLoading),
        findsOneWidget,
      );
      gate.complete();
      await tester.settle();
      expect(inSection(find.text('Salário')), findsOneWidget);
    });
  });

  group('budgets at risk', () {
    Finder inSection(Finder finder) =>
        find.descendant(of: find.byType(BudgetAlertsSection), matching: finder);
    const tall = Size(1280, 2400);

    // "Coming up" has a "Ver todos" too.
    Future<void> seeAll(WidgetTester tester) async {
      await tester.tap(inSection(find.text(pt.dashboardBudgetsSeeAll)));
      await tester.settle();
    }

    testWidgets('lists only the budgets near or past their limits', (
      tester,
    ) async {
      final server = await pumpDashboard(
        tester,
        server: ProfileServer(budgets: demoBudgets()),
        size: tall,
      );

      expect(sentTo(server, 'GET', '/api/v1/budgets').single.query, {
        'month': '2026-11',
        'asOf': '2026-11-23',
      });
      expect(find.text(pt.dashboardBudgetsTitle), findsOneWidget);
      expect(inSection(find.byType(BudgetRow)), findsNWidgets(2));
      expect(
        tester.getTopLeft(inSection(find.text('Lazer'))).dy,
        lessThan(tester.getTopLeft(inSection(find.text('Restaurantes'))).dy),
      );
      expect(inSection(find.text('Mercado')), findsNothing);
      // After "Coming up".
      expect(
        tester.getTopLeft(find.byType(UpcomingSection)).dy,
        lessThan(tester.getTopLeft(find.byType(BudgetAlertsSection)).dy),
      );
    });

    testWidgets('"See all" and a row open the budgets page', (tester) async {
      await pumpDashboard(
        tester,
        server: ProfileServer(budgets: demoBudgets()),
        size: tall,
      );

      await seeAll(tester);
      expect(tester.appLocation.toString(), '/budgets');
      expect(find.byType(BudgetsPage), findsOneWidget);

      await tester.tapLabel(pt.navDashboard);
      await tester.tap(inSection(find.text('Lazer')));
      await tester.settle();
      expect(tester.appLocation.toString(), '/budgets');
    });

    testWidgets('five at most', (tester) async {
      final server = ProfileServer(
        budgets: [
          for (final c in demoCategories())
            if (c['kind'] == 'expense')
              budgetJson(
                id: 'b-${c['id']}',
                categoryId: c['id']! as String,
                limit: 100,
              ),
        ],
      );
      server.transactions.items = [
        ...server.transactions.items,
        transactionJson(
          id: 't-bus',
          kind: 'expense',
          accountId: 'acc-checking',
          amount: 500,
          date: '2026-11-20',
          categoryId: 'cat-transport',
        ),
      ];
      await pumpDashboard(tester, server: server, size: tall);

      // Six over their limits.
      expect(inSection(find.byType(BudgetRow)), findsNWidgets(5));
    });

    testWidgets('another month shows its own, "See all" keeps it', (
      tester,
    ) async {
      await pumpDashboard(
        tester,
        server: ProfileServer(
          budgets: [
            // The TV's first installment, R$ 120,00.
            budgetJson(
              id: 'b-oct',
              categoryId: 'cat-leisure',
              month: '2026-10',
              limit: 100,
            ),
          ],
        ),
        location: '/dashboard?month=2026-10',
        size: tall,
      );

      expect(inSection(find.text('Lazer')), findsOneWidget);
      await seeAll(tester);
      expect(tester.appLocation.toString(), '/budgets?month=2026-10');
    });

    testWidgets('nothing at risk, or a failed read: no section', (
      tester,
    ) async {
      final server = ProfileServer(
        budgets: [
          budgetJson(id: 'b-1', categoryId: 'cat-groceries', limit: 100000),
        ],
      );
      await pumpDashboard(tester, server: server, size: tall);
      expect(find.text(pt.dashboardBudgetsTitle), findsNothing);

      server.fail('/api/v1/budgets', Reply.problem(500, 'internal'));
      await tester.tapLabel(pt.dashboardRefresh);
      expect(find.text(pt.dashboardBudgetsTitle), findsNothing);
      expect(find.byType(KpiTiles), findsWidgets);
      expect(find.byType(ErrorState), findsNothing);
    });
  });
}
