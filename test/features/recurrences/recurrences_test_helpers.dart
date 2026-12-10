import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/profile_server.dart';
import '../../helpers/recurrence_store.dart';
import '../transactions/transactions_test_helpers.dart';

export '../../helpers/recurrence_store.dart';
export '../transactions/transactions_test_helpers.dart';

/// The app signed in on the recurrences page (or [location]).
Future<ProfileServer> pumpRecurrences(
  WidgetTester tester, {
  ProfileServer? server,
  String location = '/recurrences',
  Size size = desktop,
  Brightness brightness = Brightness.light,
}) => pumpAccounts(
  tester,
  server: server,
  location: location,
  size: size,
  brightness: brightness,
);

/// [count] ended recurrences, `r-old-0`... (with [demoRecurrences]'s
/// magazine as the model).
List<Map<String, Object?>> endedRecurrences(int count) => [
  for (var i = 0; i < count; i++) {...demoRecurrences().last, 'id': 'r-old-$i'},
];

/// A recurrence of the demo data by id.
Map<String, Object?> demoRecurrence(String id) =>
    demoRecurrences().firstWhere((r) => r['id'] == id);
