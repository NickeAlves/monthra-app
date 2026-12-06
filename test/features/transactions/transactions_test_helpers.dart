import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/forms/select_field.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/profile_server.dart';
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

extension TransactionsTester on WidgetTester {
  /// Opens the form of a new transaction from the page's header.
  /// On a phone that is the bar's (+).
  Future<void> openNewTransaction() async {
    await tapLabel(pt.shellNewTransaction);
    expect(find.text(pt.transactionFormCreate), findsOneWidget);
  }

  /// Opens the transaction whose row reads [title].
  Future<void> openTransaction(String title) async {
    final row = find.text(title).first;
    await ensureVisible(row);
    await tap(row);
    await settle();
    expect(find.text(pt.transactionFormEditTitle), findsOneWidget);
  }
}
