import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the public page downloads ahead the files the size budget counts', () {
    // web/landing/app-prefetch.js and scripts/first-load-size.sh both name
    // what flutter.js picks per browser: one list without the other would
    // download the wrong files, or measure them.
    final script = File('web/landing/app-prefetch.js').readAsStringSync();
    final budget = File('scripts/first-load-size.sh').readAsStringSync();
    for (final browser in ['chromium', 'others']) {
      final list = RegExp('$browser: \\[([^\\]]*)\\]').firstMatch(script)!;
      final prefetched = [
        for (final m in RegExp("'/([^']+)'").allMatches(list.group(1)!))
          m.group(1)!,
      ];
      final measured = RegExp(
        '^$browser=\\(([^)]*)\\)',
        multiLine: true,
      ).firstMatch(budget)!.group(1)!.split(' ');
      expect(prefetched, isNotEmpty);
      expect(prefetched, measured, reason: browser);
    }
  });

  test('only the landing pages download the app ahead', () {
    for (final lang in ['pt', 'es', 'en']) {
      String page(String name) =>
          File('web/landing/$name.html').readAsStringSync();
      expect(page(lang), contains('/landing/app-prefetch.js'));
      expect(page('privacy-$lang'), isNot(contains('app-prefetch.js')));
    }
  });
}
