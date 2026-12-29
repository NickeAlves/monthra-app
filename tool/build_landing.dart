// Builds the public page (`/`, `/es`, `/en`) and the privacy policy from
// landing/ into web/landing/, committed (`make landing`; CI fails when they
// are stale).
//
//   dart run tool/build_landing.dart [--check]
//
// The page is plain HTML: the app draws on a canvas, which search engines
// and AI assistants cannot read. All its text, and the last day of the
// demonstration, are in the HTML; web/landing/landing.js animates it.
//
// Templates (landing/*.html) take `{{key}}` (a text of
// landing/strings/<code>.json, escaped, `{{key name=value}}` filling its
// `{name}`), `{{$1250}}` / `{{+$1250}}` (cents of a real, `+` signs them),
// `{{#icon}}` (landing/icons.svg) and `{{@name}}` (HTML built here).
import 'dart:convert';
import 'dart:io';

import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// One language of the site. [code] names its files, [tag] is the app's.
enum SiteLanguage {
  pt('pt', 'pt-BR', 'Português', '/', '/privacidade'),
  es('es', 'es-ES', 'Español', '/es', '/es/privacidad'),
  en('en', 'en-US', 'English', '/en', '/en/privacy');

  new(this.code, this.tag, this.nativeName, this.home, this.privacy);

  final String code;
  final String tag;
  final String nativeName;
  final String home;
  final String privacy;

  String get locale => tag.replaceAll('-', '_');
}

/// The demonstration's November: the entries on each side and the figures
/// of every day.
/// The rules are the app's; test/tool/build_landing_test.dart checks them
/// against its own code.
abstract final class Demo {
  static const today = 23;
  static const lastDay = 30;
  static const opening = 1500666;

  /// (day, text key, icon, cents).
  static const List<(int, String, String, int)> accounts = [
    (5, 'evSalary', 'briefcase', 850000),
    (10, 'evRent', 'house', -165000),
    (11, 'evGroceries', 'shopping-cart', -74222),
    (12, 'evSubscriptions', 'repeat', -20555),
    (14, 'evTransport', 'car', -41235),
    (17, 'evHealth', 'heart-pulse', -32988),
    (21, 'evDining', 'utensils', -49481),
    (22, 'evLeisure', 'party-popper', -28864),
    (28, 'evGym', 'heart-pulse', -15990),
  ];

  /// (day, text key, icon).
  static const List<(int, String, String)> portfolio = [
    (1, 'evCdb', 'landmark'),
    (3, 'evSell', 'chart-candlestick'),
    (payoutDay, 'evPayout', 'banknote'),
    (20, 'evQuote', 'trending-up'),
  ];

  static const cdb = 523456;

  /// The fund before November: 10 units for 384.20 plus 4.90 of fees, then
  /// 5 for 200.00.
  static const List<(int, int, int)> buys = [(10, 38420, 490), (5, 20000, 0)];

  /// Day 3: 4 units sold for 172.00, less 3.00 of fees.
  static const ({int amount, int fees, int units}) sale = (
    units: 4,
    amount: 17200,
    fees: 300,
  );
  static const payoutDay = 10;
  static const payout = 1250;

  static int get boughtUnits => buys.fold(0, (sum, b) => sum + b.$1);

  /// What the purchases cost, fees included: the base of the return.
  static int get cost => buys.fold(0, (sum, b) => sum + b.$2 + b.$3);

  static int unitsOn(int day) => boughtUnits - (day >= 3 ? sale.units : 0);

  /// The last price known on [day], in cents: the last purchase, the sale,
  /// then the quote.
  static int quoteOn(int day) => day >= 20
      ? 4150
      : day >= 3
      ? sale.amount ~/ sale.units
      : buys.last.$2 ~/ buys.last.$1;

  static int balanceOn(int day) => opening + _entriesTo(day);

  static int payoutsOn(int day) => day >= payoutDay ? payout : 0;

  /// Income less expenses: payouts count, though no balance moves.
  static int netOn(int day) => _entriesTo(day) + payoutsOn(day);

  static int fundOn(int day) => unitsOn(day) * quoteOn(day);

  static int portfolioOn(int day) => cdb + fundOn(day);

  /// The fund's total return: value, sales and payouts less the cost.
  static int profitOn(int day) =>
      fundOn(day) +
      (day >= 3 ? sale.amount - sale.fees : 0) +
      payoutsOn(day) -
      cost;

  /// Cents a unit cost on average (a sale leaves it as it was).
  static int get averagePrice => (cost / boughtUnits).round();

  static int _entriesTo(int day) =>
      accounts.where((e) => e.$1 <= day).fold(0, (sum, e) => sum + e.$4);
}

/// The amounts as the app writes them (`MoneyFormat`, `DisplayFormat`).
class SiteFormat {
  new(SiteLanguage language)
    : _money = NumberFormat.currency(
        locale: language.locale,
        name: 'BRL',
        symbol: r'R$',
        decimalDigits: 2,
      ),
      _percent = NumberFormat.decimalPercentPattern(
        locale: language.locale,
        decimalDigits: 2,
      );

  final NumberFormat _money;
  final NumberFormat _percent;

  String money(int cents, {bool signed = false}) =>
      '${_sign(cents, signed: signed)}${_money.format(cents.abs() / 100)}';

  /// [ratio] in hundredths of a percent, always signed.
  String percent(double ratio) {
    final hundredths = (ratio * 10000).round();
    return '${_sign(hundredths, signed: true)}'
        '${_percent.format(hundredths.abs() / 10000)}';
  }

  /// The patterns landing.js fills: the number's place is `#`.
  String get moneyPattern => _pattern(_money.format(1));
  String get percentPattern => _pattern(_percent.format(0.01));

  static String _pattern(String one) =>
      one.replaceFirst(RegExp('1[.,]00'), '#');

  static String _sign(int n, {required bool signed}) => n < 0
      ? '−'
      : signed && n > 0
      ? '+'
      : '';
}

/// The problems of [strings] (language code → texts), sorted: a key one
/// language lacks, an empty text, a placeholder that differs.
List<String> checkStrings(Map<String, Map<String, String>> strings) {
  final problems = <String>[];
  final keys = {for (final texts in strings.values) ...texts.keys};
  final placeholder = RegExp(r'\{(\w+)\}');
  Set<String> names(String text) => {
    for (final m in placeholder.allMatches(text)) m[1]!,
  };
  final reference = strings.values.first;
  for (final MapEntry(key: code, value: texts) in strings.entries) {
    for (final key in keys) {
      final text = texts[key];
      if (text == null || text.trim().isEmpty) {
        problems.add('$code.json: $key is missing');
      } else if (reference[key] case final other?
          when !_same(names(text), names(other))) {
        problems.add('$code.json: $key has other placeholders');
      }
    }
  }
  return problems..sort();
}

bool _same(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);

/// The generated files, by their path under web/.
Map<String, String> buildLanding(Directory source) {
  String read(String name) => File('${source.path}/$name').readAsStringSync();
  final strings = {
    for (final l in SiteLanguage.values)
      l.code: (jsonDecode(read('strings/${l.code}.json')) as Map)
          .cast<String, String>(),
  };
  final problems = checkStrings(strings);
  if (problems.isNotEmpty) throw FormatException(problems.join('\n'));
  final controller = (jsonDecode(read('controller.json')) as Map)
      .cast<String, String>();
  final used = <String>{};
  final files = <String, String>{
    for (final language in SiteLanguage.values)
      ..._Site(
        language,
        strings[language.code]!,
        controller,
        read,
        used,
      ).build(),
    'sitemap.xml': _sitemap(),
    'robots.txt': _robots,
  };
  final unused = strings.values.first.keys.toSet().difference(used);
  if (unused.isNotEmpty) {
    throw FormatException('texts no page uses: ${unused.join(', ')}');
  }
  return files;
}

class _Site {
  new(this.language, this.texts, this.controller, this.read, this.used)
    : format = SiteFormat(language);

  final SiteLanguage language;
  final Map<String, String> texts;
  final Map<String, String> controller;
  final String Function(String) read;
  final Set<String> used;
  final SiteFormat format;

  static const _escape = HtmlEscape(HtmlEscapeMode.attribute);

  Map<String, String> build() {
    final home = language.home;
    final page = render(
      read('page.html'),
      _common(
        path: home,
        title: text('metaTitle'),
        ogTitle: text('h1'),
        description: text('metaDescription'),
        paths: (l) => l.home,
      )..addAll({
        'jsonld': _json(_structuredData()),
        'demo': _json(_demo()),
        'icons': read('icons.svg').trim(),
        'days': [for (var d = 1; d <= Demo.lastDay; d++) _day(d)].join('\n'),
        'day': '${Demo.today}',
        'today': _html(
          text('js.story23', {'amount': format.money(Demo.netOn(Demo.today))}),
        ),
        'balance': format.money(Demo.balanceOn(Demo.today)),
        'net': format.money(Demo.netOn(Demo.today), signed: true),
        'value': format.money(Demo.portfolioOn(Demo.today)),
        'rate': _rate,
        'fund': format.money(Demo.fundOn(Demo.today)),
        'average': format.money(Demo.averagePrice),
        'gain': _html(
          text('js.return', {
            'amount': format.money(Demo.profitOn(Demo.today), signed: true),
            'percent': _rate,
          }),
        ),
      }),
    );
    final draft = controller.values.any(_isDraft);
    final privacy = render(
      read('privacy.html'),
      _common(
        path: language.privacy,
        title: '${text('p.title')} - Monthra',
        ogTitle: text('p.title'),
        description: text('p.description'),
        paths: (l) => l.privacy,
      )..addAll({
        'homePath': home,
        'draft': draft
            ? '  <p class="draft" data-draft>${_html(text('p.draft'))}</p>'
            : '',
        'name': _field('name'),
        'email': _field('email'),
        'database': _field('database.${language.code}'),
        'updated': _isDraft(controller['updated']!)
            ? _field('updated')
            : DateFormat.yMMMMd(language.locale)
                  .format(DateTime.parse(controller['updated']!)),
      }),
    );
    // Marked as used even when nothing is left to fill in.
    text('p.draft');
    return {
      'landing/${language.code}.html': page,
      'landing/privacy-${language.code}.html': privacy,
    };
  }

  String get _rate => format.percent(Demo.profitOn(Demo.today) / Demo.cost);

  String text(String key, [Map<String, String> values = const {}]) {
    final message = texts[key];
    if (message == null) throw FormatException('unknown text', key);
    used.add(key);
    return message.replaceAllMapped(
      RegExp(r'\{(\w+)\}'),
      (m) => values[m[1]] ?? (throw FormatException('$key needs {${m[1]}}')),
    );
  }

  String render(String template, Map<String, String> parts) =>
      template.replaceAllMapped(RegExp(r'\{\{([^{}]+)\}\}'), (m) {
        final [name, ...arguments] = m[1]!.split(' ');
        if (name.startsWith('@')) {
          final part = parts[name.substring(1)];
          if (part == null) throw FormatException('unknown part', name);
          return part;
        }
        if (name.startsWith('#')) return _icon(name.substring(1));
        if (name.contains(r'$')) return _html(_value(name));
        return _html(
          text(name, {
            for (final a in arguments)
              a.split('=').first: _value(a.split('=').last),
          }),
        );
      });

  /// `$1250` is an amount, `+$1250` a signed one, anything else itself.
  String _value(String raw) {
    final at = raw.indexOf(r'$');
    if (at < 0) return raw;
    return format.money(
      int.parse(raw.substring(at + 1)),
      signed: raw.startsWith('+'),
    );
  }

  Map<String, String> _common({
    required String path,
    required String title,
    required String ogTitle,
    required String description,
    required String Function(SiteLanguage) paths,
  }) {
    final parts = {
      'lang': language.tag,
      'code': language.code,
      'path': path,
      'title': _html(title),
      'ogTitle': _html(ogTitle),
      'description': _html(description),
      'ogLocale': language.locale,
      'logo': read('logo.svg').trim(),
      'privacyPath': language.privacy,
      'alternates': [
        for (final l in SiteLanguage.values) _alternate(l.tag, paths(l)),
        _alternate('x-default', paths(SiteLanguage.pt)),
      ].join('\n'),
      'languages': [
        for (final l in SiteLanguage.values)
          _languageLink(l, paths(l), current: l == language),
      ].join(),
    };
    parts['head'] = render(read('head.html'), parts).trimRight();
    parts['footer'] = render(read('footer.html'), parts).trimRight();
    return parts;
  }

  static String _alternate(String tag, String path) =>
      '  <link rel="alternate" hreflang="$tag" '
      'href="__PUBLIC_ORIGIN__$path">';

  static String _languageLink(
    SiteLanguage language,
    String path, {
    required bool current,
  }) {
    final mark = current ? ' aria-current="page"' : '';
    final tag = language.tag;
    return '<a href="$path" lang="$tag" hreflang="$tag"$mark>'
        '${language.nativeName}</a>';
  }

  /// A day of the timeline, as it stands today: a button with its two sides.
  String _day(int day) {
    final accounts = Demo.accounts.where((e) => e.$1 == day);
    final portfolio = Demo.portfolio.where((e) => e.$1 == day);
    final crosses = day == Demo.payoutDay;
    final names = [
      for (final e in accounts) text(e.$2),
      for (final e in portfolio) text(e.$2),
    ];
    final label = text(day == Demo.today ? 'js.dayToday' : 'js.day', {
      'day': '$day',
    });
    final events = names.isEmpty ? text('js.dayEmpty') : names.join(', ');
    final classes = [
      'on',
      if (day > Demo.today) 'later',
      if (crosses) 'cross',
    ].join(' ');
    final above = [
      for (final e in accounts) _mark(e.$3, e.$4 > 0 ? 'gain' : ''),
      if (crosses) _mark('banknote', 'gain rise'),
    ].join();
    final below = [for (final e in portfolio) _mark(e.$3, '')].join();
    final top = '<span class="up1">$above</span>';
    final bottom = '<span class="lo1">$below</span>';
    final attributes = [
      'class="$classes"',
      'type="button"',
      'aria-pressed="${day == Demo.today}"',
      'tabindex="${day == Demo.today ? 0 : -1}"',
      'aria-label="${_html('$label: $events')}"',
      'data-events="${_html(names.join('|'))}"',
    ].join(' ');
    return '          <button $attributes>'
        '$top<b class="num">$day</b>$bottom</button>';
  }

  String _mark(String icon, String classes) =>
      '<i${classes.isEmpty ? '' : ' class="$classes"'}>${_icon(icon)}</i>';

  String _icon(String name) {
    if (!read('icons.svg').contains('id="i-$name"')) {
      throw FormatException('unknown icon', name);
    }
    return '<svg class="ic" aria-hidden="true"><use href="#i-$name"/></svg>';
  }

  /// What landing.js needs: each day as [balance, net, portfolio, profit].
  Map<String, Object> _demo() => {
    'today': Demo.today,
    'days': [
      for (var d = 1; d <= Demo.lastDay; d++)
        [
          Demo.balanceOn(d),
          Demo.netOn(d),
          Demo.portfolioOn(d),
          Demo.profitOn(d),
        ],
    ],
    'base': Demo.cost,
    'fund': {
      'units': Demo.unitsOn(Demo.today),
      'quote': Demo.quoteOn(Demo.today),
      'profit': Demo.profitOn(Demo.today),
    },
    'money': format.moneyPattern,
    'percent': format.percentPattern,
    'text': {
      for (final MapEntry(:key, :value) in texts.entries)
        if (key.startsWith('js.')) (used..add(key), key.substring(3)).$2: value,
    },
  };

  Map<String, Object> _structuredData() {
    const origin = '__PUBLIC_ORIGIN__';
    const organization = {'@id': '$origin/#organization'};
    return {
      '@context': 'https://schema.org',
      '@graph': [
        {
          '@type': 'Organization',
          ...organization,
          'name': 'Monthra',
          'url': '$origin/',
          'logo': '$origin/icons/Icon-512.png',
        },
        {
          '@type': 'WebSite',
          '@id': '$origin/#website',
          'name': 'Monthra',
          'url': '$origin/',
          'inLanguage': [for (final l in SiteLanguage.values) l.tag],
          'publisher': organization,
        },
        {
          '@type': 'SoftwareApplication',
          'name': 'Monthra',
          'description': text('definition'),
          'url': '$origin${language.home}',
          'applicationCategory': 'FinanceApplication',
          'operatingSystem': 'Web',
          'inLanguage': [for (final l in SiteLanguage.values) l.tag],
          'offers': {'@type': 'Offer', 'price': 0, 'priceCurrency': 'BRL'},
          'publisher': organization,
        },
      ],
    };
  }

  String _field(String name) {
    final value = controller[name]!;
    if (_isDraft(value)) return '<mark data-draft>${_html(value)}</mark>';
    return name == 'email'
        ? '<a href="mailto:${_html(value)}">${_html(value)}</a>'
        : _html(value);
  }

  static bool _isDraft(String value) => value.startsWith('[');

  static String _html(String value) => _escape.convert(value);

  /// JSON inside a script element: `<` never closes it.
  static String _json(Object value) =>
      jsonEncode(value).replaceAll('<', r'\u003c');
}

String _sitemap() {
  final out = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
    ..writeln(
      '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" '
      'xmlns:xhtml="http://www.w3.org/1999/xhtml">',
    );
  for (final path in [
    (SiteLanguage l) => l.home,
    (SiteLanguage l) => l.privacy,
  ]) {
    for (final language in SiteLanguage.values) {
      out
        ..writeln('  <url>')
        ..writeln('    <loc>__PUBLIC_ORIGIN__${path(language)}</loc>');
      for (final l in SiteLanguage.values) {
        out.writeln(
          '    <xhtml:link rel="alternate" hreflang="${l.tag}" '
          'href="__PUBLIC_ORIGIN__${path(l)}"/>',
        );
      }
      out.writeln('  </url>');
    }
  }
  return (out..writeln('</urlset>')).toString();
}

/// Everyone may read the public pages, search engines and AI assistants
/// alike. Whether a page is indexed is the `X-Robots-Tag` header's job
/// (nginx), which a crawler only sees when it may fetch the page.
const _robots = '''
User-agent: *
Disallow: /api/

Sitemap: __PUBLIC_ORIGIN__/sitemap.xml
''';

Future<void> main(List<String> arguments) async {
  await initializeDateFormatting();
  final check = arguments.contains('--check');
  final Map<String, String> files;
  try {
    files = buildLanding(Directory('landing'));
  } on FormatException catch (e) {
    stderr.writeln('landing: $e');
    exitCode = 1;
    return;
  }
  for (final MapEntry(key: path, value: content) in files.entries) {
    final file = File('web/$path');
    if (check) {
      if (!file.existsSync() || file.readAsStringSync() != content) {
        stderr.writeln('landing: web/$path is stale, run `make landing`');
        exitCode = 1;
      }
    } else {
      file
        ..createSync(recursive: true)
        ..writeAsStringSync(content);
    }
  }
  if (exitCode == 0) stdout.writeln('landing: ${files.length} files');
}
