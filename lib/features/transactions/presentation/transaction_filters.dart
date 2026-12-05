import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/forms/select_field.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/categories/presentation/widgets/category_choices.dart';
import 'package:monthra/features/transactions/application/transactions_providers.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/domain/transactions_query.dart';
import 'package:monthra/features/transactions/presentation/transaction_labels.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Opens the filters of the transactions page over it. Answers the query
/// with the filters picked (the month and the search kept), or null when
/// the sheet was closed.
Future<TransactionsQuery?> showTransactionFilters(
  BuildContext context, {
  required TransactionsQuery query,
  required List<Account> accounts,
  required List<Category> categories,
}) => showMonthraFormSheet<TransactionsQuery>(
  context,
  barrierLabel: context.l10n.appClose,
  builder: (_) => TransactionFilters(
    query: query,
    accounts: accounts,
    categories: categories,
  ),
);

/// The type, account, category and tag a list shows. The categories
/// follow the type (none for transfers); archived accounts are there,
/// marked, since their past still counts.
class TransactionFilters extends ConsumerStatefulWidget {
  const new({
    required this.query,
    required this.accounts,
    required this.categories,
    super.key,
  });

  final TransactionsQuery query;
  final List<Account> accounts;
  final List<Category> categories;

  @override
  ConsumerState<TransactionFilters> createState() => _TransactionFiltersState();
}

class _TransactionFiltersState extends ConsumerState<TransactionFilters> {
  late TransactionsQuery _query = widget.query;

  List<Category> get _categories => switch (_query.kind) {
    null => widget.categories,
    TransactionKind.expense => [
      for (final c in widget.categories)
        if (c.kind == CategoryKind.expense) c,
    ],
    TransactionKind.income => [
      for (final c in widget.categories)
        if (c.kind == CategoryKind.income) c,
    ],
    TransactionKind.transfer || TransactionKind.unknown => const [],
  };

  void _kind(TransactionKind? kind) => setState(() {
    _query = _query.copyWith(kind: kind);
    // A category of another type would leave nothing.
    if (!_categories.any((c) => c.id == _query.categoryId)) {
      _query = _query.copyWith(categoryId: null);
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final tags = [
      for (final use
          in ref.watch(transactionTagsProvider).value ?? const <TagUse>[])
        use.tag,
    ];
    final tag = _query.tag;
    if (tag != null && !tags.contains(tag)) tags.insert(0, tag);
    final accounts = [
      for (final a in widget.accounts)
        if (!a.archived) a,
      for (final a in widget.accounts)
        if (a.archived) a,
    ];
    const gap = SizedBox(height: MonthraSpacing.x4);
    final transfers = _query.kind == TransactionKind.transfer;
    return MonthraFormSheet(
      title: l10n.transactionsFilters,
      labels: (
        close: l10n.appClose,
        discardTitle: l10n.formDiscardTitle,
        discard: l10n.formDiscard,
        keepEditing: l10n.formKeepEditing,
      ),
      actions: [
        MonthraTapTarget(
          child: ShadButton.outline(
            onPressed: () => Navigator.of(context).pop(widget.query.cleared),
            child: ButtonLabel(l10n.transactionsFiltersClear),
          ),
        ),
        MonthraTapTarget(
          child: ShadButton(
            onPressed: () => Navigator.of(context).pop(_query),
            child: ButtonLabel(l10n.transactionsFiltersApply),
          ),
        ),
      ],
      child: ShadForm(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(bottom: MonthraSpacing.x2),
                child: Text(
                  l10n.transactionsFilterKind,
                  style: theme.textTheme.small.copyWith(
                    color: theme.colorScheme.foreground,
                  ),
                ),
              ),
            ),
            SegmentedChoice<TransactionKind?>(
              label: l10n.transactionsFilterKind,
              value: _query.kind,
              onChanged: _kind,
              options: [
                for (final kind in <TransactionKind?>[
                  null,
                  ...TransactionsQuery.kinds,
                ])
                  (
                    value: kind,
                    label: transactionKindPluralLabel(l10n, kind),
                    icon: null,
                  ),
              ],
            ),
            gap,
            SelectField(
              id: 'account',
              label: l10n.transactionsFilterAccount,
              value: _query.accountId,
              none: Text(l10n.transactionsFilterAnyAccount),
              choices: accountChoices(l10n, accounts),
              onChanged: (id) => setState(
                () => _query = _query.copyWith(
                  accountId: id,
                  // An invoice belongs to its card.
                  invoice: id == _query.accountId ? _query.invoice : null,
                ),
              ),
            ),
            gap,
            SelectField(
              // The choices follow the type: start over when it changes.
              key: ValueKey(('category', _query.kind)),
              id: 'category',
              label: l10n.transactionsFilterCategory,
              value: _query.categoryId,
              none: Text(l10n.transactionsFilterAnyCategory),
              enabled: !transfers,
              description: transfers ? l10n.transactionsFilterNoCategory : null,
              choices: categoryChoices(_categories),
              onChanged: (id) =>
                  setState(() => _query = _query.copyWith(categoryId: id)),
            ),
            gap,
            SelectField(
              id: 'tag',
              label: l10n.transactionsFilterTag,
              value: _query.tag,
              none: Text(l10n.transactionsFilterAnyTag),
              choices: [
                for (final tag in tags) (id: tag, child: Text('#$tag')),
              ],
              onChanged: (tag) =>
                  setState(() => _query = _query.copyWith(tag: tag)),
            ),
          ],
        ),
      ),
    );
  }
}
