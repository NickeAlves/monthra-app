import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/recurrences/presentation/recurrence_labels.dart';
import 'package:monthra/features/settings/preferences/domain/app_locale.dart';
import 'package:monthra/l10n/l10n.dart';

import '../../helpers/frame.dart';

void main() {
  // A Friday, the 5th of March.
  final start = DateTime(2027, 3, 5);
  const rules = [
    (RecurrenceFrequency.daily, 1),
    (RecurrenceFrequency.daily, 3),
    (RecurrenceFrequency.weekly, 1),
    (RecurrenceFrequency.weekly, 2),
    (RecurrenceFrequency.monthly, 1),
    (RecurrenceFrequency.monthly, 2),
    (RecurrenceFrequency.yearly, 1),
    (RecurrenceFrequency.yearly, 2),
  ];

  for (final (locale, expected, units) in [
    (
      AppLocale.ptBr,
      [
        'Todo dia',
        'A cada 3 dias',
        'Toda semana · sexta-feira',
        'A cada 2 semanas · sexta-feira',
        'Todo mês · dia 5',
        'A cada 2 meses · dia 5',
        'Todo ano · 5 de mar.',
        'A cada 2 anos · 5 de mar.',
      ],
      ['mês', 'meses'],
    ),
    (
      AppLocale.esEs,
      [
        'Todos los días',
        'Cada 3 días',
        'Todas las semanas · viernes',
        'Cada 2 semanas · viernes',
        'Todos los meses · día 5',
        'Cada 2 meses · día 5',
        'Todos los años · 5 mar',
        'Cada 2 años · 5 mar',
      ],
      ['mes', 'meses'],
    ),
    (
      AppLocale.enUs,
      [
        'Every day',
        'Every 3 days',
        'Every week · Friday',
        'Every 2 weeks · Friday',
        'Every month · day 5',
        'Every 2 months · day 5',
        'Every year · Mar 5',
        'Every 2 years · Mar 5',
      ],
      ['month', 'months'],
    ),
  ]) {
    testWidgets('a rule in words in ${locale.name}', (tester) async {
      late List<String> labels;
      late List<String> unitLabels;
      await tester.pumpFrame(
        locale: locale,
        Builder(
          builder: (context) {
            labels = [
              for (final (frequency, interval) in rules)
                recurrenceRuleLabel(
                  context,
                  frequency: frequency,
                  interval: interval,
                  start: start,
                ),
            ];
            unitLabels = [
              for (final n in [1, 2])
                recurrenceUnitLabel(
                  context.l10n,
                  RecurrenceFrequency.monthly,
                  n,
                ),
            ];
            return const SizedBox.shrink();
          },
        ),
      );
      expect(labels, expected);
      expect(unitLabels, units);
    });
  }

  testWidgets('a recurrence is named by its description, category or '
      'destination', (tester) async {
    late List<String> titles;
    await tester.pumpFrame(
      Builder(
        builder: (context) {
          final l10n = context.l10n;
          titles = [
            recurrenceTitle(
              l10n,
              description: 'Aluguel',
              category: null,
              to: null,
              transfer: false,
            ),
            recurrenceTitle(
              l10n,
              description: '',
              category: null,
              to: null,
              transfer: false,
            ),
            recurrenceTitle(
              l10n,
              description: '',
              category: null,
              to: null,
              transfer: true,
            ),
          ];
          return const SizedBox.shrink();
        },
      ),
    );
    expect(titles, ['Aluguel', 'Transação', 'Transferência']);
  });
}
