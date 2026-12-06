import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The words and icons the category screens put on the API's values.
extension CategoryLabels on AppLocalizations {
  /// "Expense" or "Income" (a kind this build does not know reads as an
  /// expense: it can only be shown, never picked).
  String categoryKindLabel(CategoryKind kind) => switch (kind) {
    CategoryKind.income => categoryKindIncome,
    CategoryKind.expense || CategoryKind.unknown => categoryKindExpense,
  };

  /// The accessible name of the Lucide icon [name] (kebab-case); an icon
  /// outside the picker reads "Icon".
  String categoryIconLabel(String name) =>
      categoryIconName(name.replaceAll('-', '_'));

  /// The accessible name of the color [hex]; one outside the palette
  /// reads "Custom color".
  String categoryColorLabel(String hex) =>
      categoryColorName(CategoryColor.of(hex)?.name ?? 'other');
}

/// The icon of a category kind: money going out or coming in.
IconData categoryKindIcon(CategoryKind kind) => switch (kind) {
  CategoryKind.income => LucideIcons.arrowDownLeft300,
  CategoryKind.expense || CategoryKind.unknown => LucideIcons.arrowUpRight300,
};
