import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/forms/form_alert.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/features/categories/application/categories_provider.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/categories/domain/categories_view.dart';
import 'package:monthra/features/categories/presentation/category_form.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The categories page (`/categories`): the expense and the income
/// categories, each in the API's order (the defaults first), with how many
/// are held of the server's cap. A row opens the form, which also deletes;
/// "New category" opens it empty (off at the cap). Default names follow
/// the profile's language until renamed.
class CategoriesPage extends ConsumerWidget {
  const new({super.key});

  /// The content width from which the two kinds sit side by side.
  static const double twoColumnsFrom = 880;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    void create() => unawaited(showCategoryForm(context));
    final state = ref.watch(categoriesProvider);
    final categories = state.value;
    final view = categories == null ? null : CategoriesView.build(categories);
    final Widget body;
    if (view != null) {
      body = view.isEmpty
          ? EmptyState(
              icon: LucideIcons.shapes300,
              title: l10n.categoriesEmptyTitle,
              message: l10n.categoriesEmptyMessage,
              action: MonthraTapTarget(
                child: ShadButton(
                  onPressed: create,
                  leading: const Icon(LucideIcons.plus300),
                  child: ButtonLabel(l10n.categoriesCreateFirst),
                ),
              ),
            )
          : _CategoriesList(
              view: view,
              onOpen: (category) =>
                  unawaited(showCategoryForm(context, category: category)),
            );
    } else if (state case AsyncError(:final error)) {
      body = ErrorState(
        title: l10n.categoriesLoadError,
        message: error is ApiException ? l10n.apiError(error).message : null,
        onRetry: () => ref.invalidate(categoriesProvider),
        retryLabel: l10n.appRetry,
      );
    } else {
      body = const CategoriesSkeleton();
    }
    return MonthraPage(
      title: l10n.categoriesTitle,
      description: l10n.categoriesDescription,
      actions: [
        if (view != null && !view.isEmpty)
          MonthraTapTarget(
            child: ShadButton(
              enabled: view.canCreate,
              onPressed: create,
              leading: const Icon(LucideIcons.plus300),
              child: ButtonLabel(l10n.categoriesNew),
            ),
          ),
      ],
      child: body,
    );
  }
}

class _CategoriesList extends StatelessWidget {
  const new({required this.view, required this.onOpen});

  final CategoriesView view;
  final ValueChanged<Category> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final narrow = context.monthraBreakpoint == MonthraBreakpoint.mobile;
    final gap = narrow ? MonthraSpacing.x6 : MonthraSpacing.x8;
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide =
            constraints.maxWidth >= CategoriesPage.twoColumnsFrom;
        final expense = _KindSection(
          title: l10n.categoriesExpenses,
          empty: l10n.categoriesNoExpense,
          categories: view.expense,
          // The first block sits right under the page's title; side by
          // side, both do.
          divider: false,
          onOpen: onOpen,
        );
        final income = _KindSection(
          title: l10n.categoriesIncome,
          empty: l10n.categoriesNoIncome,
          categories: view.income,
          divider: !sideBySide,
          onOpen: onOpen,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.categoriesCount(view.total, CategoryLimits.maxCategories),
              style: theme.textTheme.muted.copyWith(
                color: theme.colorScheme.mutedForeground,
              ),
            ),
            if (!view.canCreate) ...[
              const SizedBox(height: MonthraSpacing.x3),
              FormAlert(
                message: l10n.categoriesLimitReached(
                  CategoryLimits.maxCategories,
                ),
              ),
            ],
            const SizedBox(height: MonthraSpacing.x6),
            if (sideBySide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: expense),
                  SizedBox(width: gap),
                  Expanded(child: income),
                ],
              )
            else ...[
              expense,
              SizedBox(height: gap),
              income,
            ],
          ],
        );
      },
    );
  }
}

/// The categories of one kind, or a line saying there are none.
class _KindSection extends StatelessWidget {
  const new({
    required this.title,
    required this.empty,
    required this.categories,
    required this.divider,
    required this.onOpen,
  });

  final String title;
  final String empty;
  final List<Category> categories;
  final bool divider;
  final ValueChanged<Category> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return MonthraSection(
      divider: divider,
      title: Text(title),
      child: categories.isEmpty
          ? Text(
              empty,
              style: theme.textTheme.muted.copyWith(
                color: theme.colorScheme.mutedForeground,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final category in categories)
                  CategoryRow(
                    category: category,
                    onPressed: () => onOpen(category),
                  ),
              ],
            ),
    );
  }
}

/// One category in a list: its icon, name and color. A tap (or Enter)
/// opens it.
class CategoryRow extends StatelessWidget {
  const new({required this.category, required this.onPressed, super.key});

  final Category category;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    return TappableRow(
      onPressed: onPressed,
      child: Row(
        children: [
          CategoryIcon(icon: category.icon),
          const SizedBox(width: MonthraSpacing.x3),
          Expanded(
            child: Text(
              category.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.label.copyWith(color: scheme.foreground),
            ),
          ),
          const SizedBox(width: MonthraSpacing.x3),
          CategoryDot(category.color, size: 10),
          const SizedBox(width: MonthraSpacing.x2),
          ExcludeSemantics(
            child: Icon(
              LucideIcons.chevronRight300,
              size: 16,
              color: scheme.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

/// The categories page's shape while it loads, read once as "loading".
class CategoriesSkeleton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: context.l10n.categoriesLoading,
    child: ExcludeSemantics(
      child: MonthraSection(
        divider: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Skeleton(width: 120),
            for (var i = 0; i < 5; i++) ...[
              const SizedBox(height: MonthraSpacing.x4),
              const Row(
                children: [
                  Skeleton(width: 36, height: 36),
                  SizedBox(width: MonthraSpacing.x3),
                  Skeleton(width: 160, height: MonthraSpacing.x3),
                ],
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
