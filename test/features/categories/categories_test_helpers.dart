import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/auth_fixtures.dart';
import '../../helpers/profile_server.dart';
import '../accounts/accounts_test_helpers.dart';

/// The app signed in on the categories page (or [location]).
Future<ProfileServer> pumpCategories(
  WidgetTester tester, {
  ProfileServer? server,
  String location = '/categories',
  Size size = desktop,
  Brightness brightness = Brightness.light,
}) => pumpAccounts(
  tester,
  server: server ?? ProfileServer(me: meJson(theme: brightness.name)),
  location: location,
  size: size,
  brightness: brightness,
);

/// The request bodies sent to [method] [path].
List<Object?> bodies(ProfileServer server, String method, String path) => [
  for (final r in server.adapter.sent)
    if (r.method == method && r.path == path) r.data,
];

/// The button whose label reads [label].
ShadButton buttonOf(WidgetTester tester, String label) => tester.widget(
  find.ancestor(of: find.text(label), matching: find.byType(ShadButton)).first,
);

/// Opens [name]'s form from the list.
Future<void> open(WidgetTester tester, String name) async {
  await tester.ensureVisible(find.text(name).first);
  await tester.tap(find.text(name).first);
  await tester.settle();
  expect(find.text(pt.categoryFormEditTitle), findsOneWidget);
}

/// Deletes the open category through its form and the confirmation.
Future<void> askToDelete(WidgetTester tester) async {
  await tester.tapLabel(pt.categoryFormDelete);
  expect(find.text(pt.categoryDeleteTitle), findsOneWidget);
  await tester.tap(find.text(pt.categoryDeleteConfirm).last);
  await tester.settle();
}
