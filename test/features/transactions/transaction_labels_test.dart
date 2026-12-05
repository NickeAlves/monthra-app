import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/features/settings/preferences/domain/app_locale.dart';
import 'package:monthra/features/transactions/presentation/transaction_labels.dart';

import '../../helpers/finance_fixtures.dart';
import '../../helpers/frame.dart';

void main() {
  final days = [
    DateTime(2026, 11, 23),
    DateTime(2026, 11, 22),
    DateTime(2026, 11, 24),
    DateTime(2026, 11, 18),
    DateTime(2025, 12, 31),
  ];

  for (final (locale, expected) in [
    (
      AppLocale.ptBr,
      [
        'Hoje',
        'Ontem',
        'Amanhã',
        'Qua., 18 de nov.',
        'Qua., 31 de dez. de 2025',
      ],
    ),
    (
      AppLocale.esEs,
      ['Hoy', 'Ayer', 'Mañana', 'Mié, 18 nov', 'Mié, 31 dic 2025'],
    ),
    (
      AppLocale.enUs,
      ['Today', 'Yesterday', 'Tomorrow', 'Wed, Nov 18', 'Wed, Dec 31, 2025'],
    ),
  ]) {
    testWidgets('dayHeading in ${locale.name}', (tester) async {
      late List<String> headings;
      await tester.pumpFrame(
        locale: locale,
        Builder(
          builder: (context) {
            headings = [for (final d in days) dayHeading(context, d, testNow)];
            return const SizedBox.shrink();
          },
        ),
      );
      expect(headings, expected);
    });
  }
}
