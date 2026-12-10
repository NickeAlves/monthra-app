import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/recurrences/domain/scheduled_moves.dart';

import '../../helpers/recurrence_store.dart';

void main() {
  final today = DateTime(2026, 11, 23);
  final demo = [for (final r in demoRecurrences()) Recurrence.fromJson(r)];
  Recurrence only(String id) => demo.singleWhere((r) => r.id == id);

  int moves(
    String accountId,
    DateTime through, {
    Iterable<Recurrence>? recurrences,
    DateTime? after,
  }) => scheduledMoves(
    recurrences ?? demo,
    accountId,
    after: after ?? today,
    through: through,
  );

  test('a monthly income counts from its next day on', () {
    final salary = [only('r-salary')];
    expect(
      moves('acc-checking', DateTime(2026, 12, 4), recurrences: salary),
      0,
    );
    expect(
      moves('acc-checking', DateTime(2026, 12, 5), recurrences: salary),
      850000,
    );
    expect(
      moves('acc-checking', DateTime(2027, 1, 31), recurrences: salary),
      1700000,
    );
  });

  test('a weekly transfer leaves one account and reaches the other', () {
    final savings = [only('r-savings')];
    // November 27 and the four Fridays of December.
    expect(
      moves('acc-checking', DateTime(2026, 12, 31), recurrences: savings),
      -250000,
    );
    expect(
      moves('acc-savings', DateTime(2026, 12, 31), recurrences: savings),
      250000,
    );
  });

  test('an end stops it, an ended one moves nothing', () {
    // December to May on the card.
    expect(
      moves(
        'acc-card',
        DateTime(2027, 12, 31),
        recurrences: [only('r-course')],
      ),
      -19000 * 6,
    );
    expect(
      moves(
        'acc-checking',
        DateTime(2027, 12, 31),
        recurrences: [only('r-magazine')],
      ),
      0,
    );
  });

  test('only the days after [after] count', () {
    // From December 10 on: the streaming on the 12th, not the rent on the
    // 10th nor the salary on the 5th; the Fridays 11, 18 and 25.
    expect(
      moves(
        'acc-checking',
        DateTime(2026, 12, 31),
        after: DateTime(2026, 12, 10),
      ),
      -3990 - 3 * 50000,
    );
  });

  test('every recurrence of the account adds up, others stay out', () {
    // December: salary, rent, streaming, five transfers out (Nov 27 too).
    expect(
      moves('acc-checking', DateTime(2026, 12, 31)),
      850000 - 250000 - 3990 - 5 * 50000,
    );
    expect(moves('acc-usd', DateTime(2026, 12, 31)), -1500);
    expect(moves('acc-nowhere', DateTime(2027, 12, 31)), 0);
    expect(moves('acc-checking', DateTime(2026, 11, 20)), 0);
  });
}
