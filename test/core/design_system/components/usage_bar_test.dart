import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/design_system/design_system.dart';

import '../../../helpers/frame.dart';

void main() {
  group('UsageShares.of', () {
    test('keeps shares inside the bar', () {
      expect(
        UsageShares.of(used: 0.4, scheduled: 0.2),
        const UsageShares(used: 0.4, scheduled: 0.2),
      );
      expect(
        UsageShares.of(used: -1, scheduled: -0.5),
        const UsageShares(used: 0, scheduled: 0),
      );
      expect(UsageShares.of(used: double.nan).used, 0);
    });

    test('scheduled fills only what used left', () {
      final full = UsageShares.of(used: 0.9, scheduled: 0.3);
      expect(full.used, 0.9);
      expect(full.scheduled, closeTo(0.1, 1e-9));
      expect(
        UsageShares.of(used: 1.4, scheduled: 0.3),
        const UsageShares(used: 1, scheduled: 0),
      );
    });

    test('lerps both stretches', () {
      const from = UsageShares(used: 0, scheduled: 0.2);
      const to = UsageShares(used: 0.5, scheduled: 0);
      expect(from.lerp(to, 0.5), const UsageShares(used: 0.25, scheduled: 0.1));
    });
  });

  testWidgets('is decorative and as tall as its tick needs', (tester) async {
    await tester.pumpFrame(
      const Column(
        children: [
          UsageBar(key: Key('plain'), used: 0.5, color: Color(0xFF000000)),
          UsageBar(
            key: Key('tick'),
            used: 0.5,
            scheduled: 0.2,
            marker: 0.8,
            color: Color(0xFF000000),
          ),
        ],
      ),
    );
    expect(tester.getSize(find.byKey(const Key('plain'))).height, 6);
    expect(tester.getSize(find.byKey(const Key('tick'))).height, 10);
    expect(
      find.descendant(
        of: find.byKey(const Key('tick')),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
  });
}
