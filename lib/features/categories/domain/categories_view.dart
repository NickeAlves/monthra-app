import 'package:flutter/foundation.dart' show immutable;
import 'package:monthra/features/categories/data/models/category.dart';

/// The categories page's content: the expense and the income categories,
/// each in the API's order (the defaults in their curated order, then the
/// person's own, oldest first). A kind this build does not know shows in
/// neither list, but still counts toward the cap.
@immutable
final class CategoriesView {
  const new({required this.expense, required this.income, required this.total});

  factory build(List<Category> categories) => CategoriesView(
    expense: List.unmodifiable(
      categories.where((c) => c.kind == CategoryKind.expense),
    ),
    income: List.unmodifiable(
      categories.where((c) => c.kind == CategoryKind.income),
    ),
    total: categories.length,
  );

  final List<Category> expense;
  final List<Category> income;

  /// Every category held, the server's count for its cap.
  final int total;

  bool get isEmpty => expense.isEmpty && income.isEmpty;

  /// Whether another category fits under the server's cap.
  bool get canCreate => total < CategoryLimits.maxCategories;

  /// The categories that may take [category]'s transactions when it is
  /// deleted: the others of its kind, in the list's order.
  List<Category> reassignTargets(Category category) => [
    for (final c in switch (category.kind) {
      CategoryKind.expense => expense,
      CategoryKind.income => income,
      CategoryKind.unknown => const <Category>[],
    })
      if (c.id != category.id) c,
  ];
}
