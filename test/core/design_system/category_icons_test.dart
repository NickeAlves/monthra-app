import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/design_system/catalog/sample_categories.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  test('the default categories are the 22 the server seeds', () {
    expect(sampleCategories, hasLength(22));
    expect(sampleCategories.map((c) => c.key).toSet(), hasLength(22));
    expect(sampleCategories.where((c) => c.income), hasLength(6));
  });

  test('every default category icon resolves to its own glyph', () {
    for (final category in sampleCategories) {
      expect(
        CategoryIcons.byName,
        contains(category.icon),
        reason: category.key,
      );
    }
    expect(CategoryIcons.resolve('shopping-cart'), LucideIcons.shoppingCart300);
    expect(CategoryIcons.resolve('hand-heart'), LucideIcons.handHeart300);
  });

  test('an unknown name falls back to the tag icon', () {
    expect(CategoryIcons.resolve('not-an-icon'), CategoryIcons.fallback);
    expect(CategoryIcons.resolve(''), LucideIcons.tag300);
  });

  group('the picker set', () {
    final picker = [for (final names in CategoryIcons.groups.values) ...names];

    test('has every theme, in the enum order, none empty', () {
      expect(CategoryIcons.groups.keys, CategoryIconGroup.values);
      for (final MapEntry(:key, :value) in CategoryIcons.groups.entries) {
        expect(value, isNotEmpty, reason: key.name);
      }
    });

    test('lists each icon once and only icons the map draws', () {
      expect(picker.toSet(), hasLength(picker.length));
      expect(picker.toSet(), CategoryIcons.byName.keys.toSet());
    });

    test('offers every default category icon', () {
      for (final category in sampleCategories) {
        expect(picker, contains(category.icon), reason: category.key);
      }
    });

    test('names are kebab-case like the server checks', () {
      final kebab = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');
      for (final name in picker) {
        expect(kebab.hasMatch(name), isTrue, reason: name);
        expect(name.length, lessThanOrEqualTo(64), reason: name);
      }
    });

    test('every icon is a distinct glyph', () {
      final glyphs = CategoryIcons.byName.values.map((i) => i.codePoint);
      expect(glyphs.toSet(), hasLength(CategoryIcons.byName.length));
    });
  });

  group('the palette', () {
    test('holds every default color', () {
      for (final category in sampleCategories) {
        expect(
          CategoryColor.of(category.color),
          isNotNull,
          reason: category.key,
        );
      }
    });

    test('colors are distinct #RRGGBB in upper case', () {
      final hexes = CategoryColor.values.map((c) => c.hex).toList();
      expect(hexes.toSet(), hasLength(hexes.length));
      for (final hex in hexes) {
        expect(parseHexColor(hex), isNotNull, reason: hex);
        expect(hex, hex.toUpperCase());
      }
    });

    test('finds a color in any case, and nothing outside the palette', () {
      expect(CategoryColor.of('#1e6b52'), CategoryColor.forest);
      expect(CategoryColor.of('#123456'), isNull);
      expect(CategoryColor.of('nope'), isNull);
    });
  });
}
