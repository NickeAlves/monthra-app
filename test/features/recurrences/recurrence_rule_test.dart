import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/recurrences/domain/recurrence_rule.dart';

RecurrenceRule _rule(
  RecurrenceFrequency frequency,
  int interval,
  String start, [
  String? end,
]) => RecurrenceRule(
  frequency: frequency,
  interval: interval,
  start: parseCivilDate(start),
  end: end == null ? null : parseCivilDate(end),
);

List<String> _nth(RecurrenceRule rule, int count) => [
  for (var k = 0; k < count; k++) civilDate(rule.nth(k)),
];

/// The cases of monthra-server's `TestRecurrenceRuleNth` and
/// `TestRecurrenceRuleNextOn` (`internal/domain/recurrence_test.go`).
void main() {
  const daily = RecurrenceFrequency.daily;
  const weekly = RecurrenceFrequency.weekly;
  const monthly = RecurrenceFrequency.monthly;
  const yearly = RecurrenceFrequency.yearly;

  test('nth counts from the start, months from the original day', () {
    expect(_nth(_rule(monthly, 1, '2027-01-31'), 4), [
      '2027-01-31',
      '2027-02-28',
      '2027-03-31',
      '2027-04-30',
    ], reason: 'the original day comes back');
    expect(_nth(_rule(yearly, 1, '2024-02-29'), 5), [
      '2024-02-29',
      '2025-02-28',
      '2026-02-28',
      '2027-02-28',
      '2028-02-29',
    ]);
    expect(_nth(_rule(weekly, 2, '2026-11-02'), 4), [
      '2026-11-02',
      '2026-11-16',
      '2026-11-30',
      '2026-12-14',
    ]);
    expect(_nth(_rule(daily, 3, '2026-12-30'), 3), [
      '2026-12-30',
      '2027-01-02',
      '2027-01-05',
    ]);
    expect(_nth(_rule(monthly, 6, '2026-01-31'), 3), [
      '2026-01-31',
      '2026-07-31',
      '2027-01-31',
    ]);
  });

  test('nextOn is the first occurrence on or after a day', () {
    final cases = <String, (RecurrenceRule, String, String?)>{
      'before the start': (
        _rule(monthly, 1, '2026-08-05'),
        '2020-01-01',
        '2026-08-05',
      ),
      'on an occurrence': (
        _rule(monthly, 1, '2026-08-05'),
        '2026-11-05',
        '2026-11-05',
      ),
      'between two': (
        _rule(monthly, 1, '2026-08-05'),
        '2026-11-06',
        '2026-12-05',
      ),
      'clamped in a short month': (
        _rule(monthly, 1, '2027-01-31'),
        '2027-02-01',
        '2027-02-28',
      ),
      'after a clamped day': (
        _rule(monthly, 1, '2027-01-31'),
        '2027-03-01',
        '2027-03-31',
      ),
      'every other month': (
        _rule(monthly, 2, '2026-01-10'),
        '2026-02-01',
        '2026-03-10',
      ),
      'every other month, its day': (
        _rule(monthly, 2, '2026-01-10'),
        '2026-03-11',
        '2026-05-10',
      ),
      'weekly': (_rule(weekly, 2, '2026-11-02'), '2026-11-03', '2026-11-16'),
      'daily': (_rule(daily, 3, '2026-12-30'), '2027-01-01', '2027-01-02'),
      'yearly on a leap day': (
        _rule(yearly, 1, '2024-02-29'),
        '2027-03-01',
        '2028-02-29',
      ),
      'the end is included': (
        _rule(monthly, 1, '2026-08-05', '2026-12-05'),
        '2026-12-01',
        '2026-12-05',
      ),
      'past the end': (
        _rule(monthly, 1, '2026-08-05', '2026-12-04'),
        '2026-12-01',
        null,
      ),
      'past MaxDate': (
        _rule(yearly, 1, '2099-12-31'),
        '2100-12-31',
        '2100-12-31',
      ),
      'after MaxDate': (_rule(yearly, 1, '2100-06-01'), '2100-06-02', null),
    };
    for (final MapEntry(key: name, value: (rule, on, want)) in cases.entries) {
      final got = rule.nextOn(parseCivilDate(on));
      expect(got == null ? null : civilDate(got), want, reason: name);
    }
  });

  test('take lists the next ones up to the end', () {
    final rule = _rule(monthly, 1, '2026-08-05', '2026-12-05');
    expect(rule.take(parseCivilDate('2026-10-01'), 5).map(civilDate), [
      '2026-10-05',
      '2026-11-05',
      '2026-12-05',
    ]);
    expect(rule.take(parseCivilDate('2026-12-06'), 5), isEmpty);
  });

  test('endAfter is the last of a number of occurrences', () {
    expect(civilDate(_rule(weekly, 1, '2026-11-02').endAfter(6)), '2026-12-07');
    expect(
      civilDate(_rule(monthly, 1, '2027-01-31').endAfter(2)),
      '2027-02-28',
    );
    expect(civilDate(_rule(daily, 1, '2026-11-23').endAfter(1)), '2026-11-23');
  });
}
