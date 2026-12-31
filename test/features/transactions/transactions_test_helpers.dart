import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/forms/select_field.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_row.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/finance_fixtures.dart';
import '../../helpers/profile_server.dart';
import '../../helpers/transaction_store.dart';
import '../accounts/accounts_test_helpers.dart';

export '../accounts/accounts_test_helpers.dart';

/// The app signed in on the transactions page (or [location]).
Future<ProfileServer> pumpTransactions(
  WidgetTester tester, {
  ProfileServer? server,
  String location = '/transactions',
  Size size = desktop,
  Brightness brightness = Brightness.light,
}) => pumpAccounts(
  tester,
  server: server,
  location: location,
  size: size,
  brightness: brightness,
);

/// The select labeled [label] (a `SelectField`).
Finder selectOf(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is SelectField && w.label == label),
  matching: find.byType(ShadSelect<String>),
);

/// The request bodies and queries sent to [method] [path].
List<({Object? data, Map<String, String> query})> sentTo(
  ProfileServer server,
  String method,
  String path,
) => [
  for (final r in server.adapter.sent)
    if (r.method == method && r.path == path) (data: r.data, query: r.query),
];

/// [count] groceries ("Compra 0" to the last) on [accountId], spread over
/// the first 22 days of [testMonth].
List<Map<String, Object?>> manyTransactions(
  int count, {
  String accountId = 'acc-checking',
}) => [
  for (var i = 0; i < count; i++)
    transactionJson(
      id: 't-${i.toString().padLeft(3, '0')}',
      kind: 'expense',
      accountId: accountId,
      categoryId: 'cat-groceries',
      amount: 1000 + i,
      date: civilDate(testMonth.day(1 + i % 22)),
      description: 'Compra $i',
    ),
];

/// The most rows a phone may hold built: the screen, what the viewport
/// keeps ready around it and some slack, whatever the pages read.
const maxBuiltRows = 40;

/// The scroll view of the page shown.
final Finder pageScrollable = find
    .descendant(of: find.byType(MonthraPage), matching: find.byType(Scrollable))
    .first;

extension TransactionsTester on WidgetTester {
  /// Where the page is scrolled.
  ScrollPosition get pagePosition =>
      state<ScrollableState>(pageScrollable).position;

  /// The transaction rows built, on screen or not.
  int get builtRows =>
      find.byType(TransactionRow, skipOffstage: false).evaluate().length;

  /// Scrolls to the end of the list, a screen at a time, reading every
  /// page; [onScreen] runs at each stop.
  Future<void> scrollToEnd({void Function()? onScreen}) async {
    for (var i = 0; i < 400; i++) {
      onScreen?.call();
      final position = pagePosition;
      if (position.extentAfter == 0) {
        await settle();
        if (pagePosition.extentAfter == 0) return;
        continue;
      }
      position.jumpTo(
        (position.pixels + position.viewportDimension * 0.8).clamp(
          0,
          position.maxScrollExtent,
        ),
      );
      await settle();
    }
    fail('the list never ends');
  }

  /// Scrolls down until [finder] is built and on screen.
  Future<void> scrollTo(Finder finder) async {
    if (finder.evaluate().isEmpty) {
      await scrollUntilVisible(finder, 300, scrollable: pageScrollable);
    }
    await ensureVisible(finder.first);
    await pump();
  }

  /// Opens the form of a new transaction from the page's header.
  /// On a phone that is the bar's (+).
  Future<void> openNewTransaction() async {
    await tapLabel(pt.shellNewTransaction);
    expect(find.text(pt.transactionFormCreate), findsOneWidget);
  }

  /// Opens the transaction whose row reads [title].
  Future<void> openTransaction(String title) async {
    final row = find.text(title);
    await scrollTo(row);
    await tap(row.first);
    await settle();
    expect(find.text(pt.transactionFormEditTitle), findsOneWidget);
  }
}
