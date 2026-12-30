import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:monthra/app/routes.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/core/money/money_format.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/accounts/domain/card_cycle.dart';
import 'package:monthra/features/investments/domain/fixed_decimal.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/recurrences/domain/recurrence_rule.dart';
import 'package:monthra/features/settings/preferences/domain/app_locale.dart';
import 'package:monthra/features/transactions/domain/transaction_rules.dart';

import '../../tool/build_landing.dart';
import '../helpers/investment_store.dart';

Map<String, Object?> _demoOf(String page) => jsonDecode(
  RegExp('<script type="application/json" id="demo">(.*)</script>')
      .firstMatch(page)![1]!,
) as Map<String, Object?>;

Future<void> main() async {
  // Before the pages are built below, not in a setUpAll: the privacy
  // policy writes its date.
  await initializeDateFormatting();

  final files = buildLanding(Directory('landing'));

  test('the committed pages are current', () {
    for (final MapEntry(key: path, :value) in files.entries) {
      expect(File('web/$path').readAsStringSync(), value, reason: path);
    }
  });

  test('the body leaves the vertical scroll alone', () {
    // The body's overflow becomes the window's, where `clip` means
    // `hidden`: with it on both axes Safari does not scroll the page.
    final css = File('web/landing/landing.css').readAsStringSync();
    for (final selector in ['html', 'body', r'\.stage']) {
      final rules = RegExp('^$selector \\{([^}]*)\\}', multiLine: true);
      for (final rule in rules.allMatches(css)) {
        expect(
          rule[1],
          isNot(matches(RegExp(r'overflow(-y)?:\s*(clip|hidden)\s*;'))),
          reason: selector,
        );
      }
    }
    expect(css, contains('overflow: clip visible;'));
  });

  group("the demonstration follows the app's rules", () {
    test('the fund is worth what the portfolio says', () {
      // The same movements as the tests' portfolio, under another name.
      final portfolio = demoPortfolio();
      final store = InvestmentStore(
        accounts: () => [],
        categories: () => [],
        investments: portfolio.investments,
        movements: portfolio.movements,
      );
      final position = store.positionOf('inv-petr');
      expect(position['value'], Demo.fundOn(Demo.today));
      expect(position['contributed'], Demo.cost);
      expect(position['totalReturn'], Demo.profitOn(Demo.today));
      expect(
        position['returnBps'],
        (Demo.profitOn(Demo.today) * 10000 / Demo.cost).round(),
      );
      final average = FixedDecimal.tryParseInput(
        position['averagePrice']! as String,
      )!;
      expect(
        TradeMath.amountOf(FixedDecimal.tryParseInput('1')!, average),
        Demo.averagePrice,
      );
    });

    test('a payout moves the result and not the balance', () {
      int step(int Function(int) figure) =>
          figure(Demo.payoutDay) - figure(Demo.payoutDay - 1);
      expect(step(Demo.netOn) - step(Demo.balanceOn), Demo.payout);
      expect(step(Demo.profitOn), Demo.payout);
      expect(step(Demo.portfolioOn), 0);
    });

    test('buying 10 units at 41.50 costs what the tap adds', () {
      final total = TradeMath.amountOf(
        FixedDecimal.tryParseInput('10')!,
        FixedDecimal.tryParseInput('41.50')!,
      );
      expect(total, 41500);
      expect(
        File('web/landing/landing.js').readAsStringSync(),
        contains('value: $total, base: $total'),
      );
    });

    test('salary, rent and streaming repeat on their day', () {
      for (final (day, next) in [
        (5, DateTime(2026, 11, 5)),
        (10, DateTime(2026, 11, 10)),
      ]) {
        final rule = RecurrenceRule(
          frequency: RecurrenceFrequency.monthly,
          interval: 1,
          start: DateTime(2026, 1, day),
        );
        expect(rule.nextOn(DateTime(2026, 11)), next);
      }
      final streaming = RecurrenceRule(
        frequency: RecurrenceFrequency.monthly,
        interval: 1,
        start: DateTime(2026, 1, 12),
      );
      expect(
        streaming.nextOn(DateTime(2026, 11, Demo.today + 1)),
        DateTime(2026, 12, 12),
      );
    });

    test('three installments land on December, January and February', () {
      final plan = InstallmentPlan.split(120000, 3, DateTime(2026, 11, 23))!;
      expect(plan.amounts, [40000, 40000, 40000]);
      const card = CardSettings(closingDay: 3, dueDay: 10);
      expect(plan.dates.map(card.invoiceFor), const [
        YearMonth(2026, 12),
        YearMonth(2027, 1),
        YearMonth(2027, 2),
      ]);
    });
  });

  for (final language in SiteLanguage.values) {
    group(language.tag, () {
      final page = files['landing/${language.code}.html']!;
      final privacy = files['landing/privacy-${language.code}.html']!;

      test('amounts read as in the app', () {
        final locale = AppLocale.values
            .firstWhere((l) => l.tag == language.tag)
            .locale;
        final format = SiteFormat(language);
        for (final cents in [0, 5, 123456, -165000, 1938321]) {
          expect(
            format.money(cents, signed: true),
            MoneyFormat.format(
              cents,
              Currency.brl,
              locale,
              sign: MoneySign.always,
            ),
          );
        }
        expect(page, contains(format.money(Demo.balanceOn(Demo.today))));
        // What landing.js fills to write the same amounts.
        final one = format.moneyPattern.replaceFirst(
          '#',
          MoneyFormat.number(123456, Currency.brl, locale),
        );
        expect(one, format.money(123456));
      });

      test('every day of the script is the one of the rules', () {
        final days = _demoOf(page)['days']! as List<Object?>;
        expect(days, hasLength(Demo.lastDay));
        expect(days[Demo.today - 1], [
          Demo.balanceOn(Demo.today),
          Demo.netOn(Demo.today),
          Demo.portfolioOn(Demo.today),
          Demo.profitOn(Demo.today),
        ]);
      });

      test('has no inline code or style, which the CSP refuses', () {
        for (final html in [page, privacy]) {
          expect(html, isNot(matches(RegExp(r'\sstyle="|\son\w+="|<style'))));
          for (final m in RegExp('<script([^>]*)>').allMatches(html)) {
            expect(m[1], anyOf(contains('src="/landing/'), contains('json"')));
          }
          expect(html, isNot(contains('{{')));
        }
      });

      test('has one address, its translations and one main heading', () {
        for (final (html, path) in [
          (page, language.home),
          (privacy, language.privacy),
        ]) {
          expect(
            html,
            contains('rel="canonical" href="__PUBLIC_ORIGIN__$path"'),
          );
          expect('hreflang="x-default"'.allMatches(html), hasLength(1));
          expect('<h1'.allMatches(html), hasLength(1));
        }
      });

      test('fits a search result', () {
        String meta(RegExp pattern) => pattern.firstMatch(page)![1]!;
        expect(meta(RegExp('<title>(.*)</title>')).length, lessThan(61));
        expect(
          meta(RegExp('name="description" content="(.*)"')).length,
          inInclusiveRange(110, 160),
        );
      });

      test('leads to the sign-up and sign-in of the app', () {
        expect(page, contains('href="${AppRoutes.register}"'));
        expect(page, contains('href="${AppRoutes.login}"'));
      });

      test('describes the app without a rating', () {
        final graph =
            (jsonDecode(
                  RegExp(r'<script type="application/ld\+json">(.*)</script>')
                      .firstMatch(page)![1]!,
                ) as Map<String, Object?>)['@graph']!
                as List<Object?>;
        expect(graph, hasLength(3));
        expect(page, isNot(contains('aggregateRating')));
      });
    });
  }

  test('nginx serves every address of the site', () {
    final nginx = File('nginx/nginx.conf').readAsStringSync();
    for (final l in SiteLanguage.values) {
      for (final (path, file) in [
        (l.home, l.code),
        (l.privacy, 'privacy-${l.code}'),
      ]) {
        expect(
          nginx,
          matches(
            RegExp('location = $path +\\{ rewrite \\^ /landing/$file.html'),
          ),
        );
      }
    }
  });

  test('the boot script reads the keys the app writes and opens home', () {
    final boot = File('web/landing/landing-boot.js').readAsStringSync();
    String key(String file) =>
        RegExp(r"const String \w+HintKey = '([\w.]+)'")
            .firstMatch(File(file).readAsStringSync())![1]!;
    expect(
      boot,
      contains("'${key('lib/features/auth/data/session_hint_web.dart')}'"),
    );
    expect(boot, contains("'${key('lib/core/platform/boot_hint_web.dart')}'"));
    expect(boot, contains("'${AppRoutes.home}'"));
  });

  group('checkStrings', () {
    test('accepts languages that agree', () {
      expect(
        checkStrings({
          'pt': {'a': 'Oi {name}'},
          'es': {'a': 'Hola {name}'},
        }),
        isEmpty,
      );
    });

    test('finds a missing, an empty and a mismatched text', () {
      expect(
        checkStrings({
          'pt': {'a': 'Oi {name}', 'b': 'B', 'c': 'C'},
          'es': {'a': 'Hola', 'b': ' '},
        }),
        [
          'es.json: a has other placeholders',
          'es.json: b is missing',
          'es.json: c is missing',
        ],
      );
    });
  });
}
