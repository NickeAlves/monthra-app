import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:monthra/app/routes.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/transactions/application/transactions_providers.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/domain/transaction_rules.dart';
import 'package:monthra/features/transactions/presentation/transaction_form.dart';
import 'package:monthra/features/transactions/presentation/transaction_labels.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_row.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The pages of a [TransactionsFeed] read so far, with the occurrences the
/// recurrences will still record ([scheduled], merged in by
/// [mergeScheduled]), one [MonthraSection] per day (newest first,
/// `dayHeading`); a recorded row opens the transaction's form, a projected
/// one its recurrence's page. Then "Load more" while more pages remain.
/// A sliver ([MonthraPage.slivers]) that builds only what is near the
/// screen, however many pages were read.
/// The transactions page and an account's statement ([perspective], with
/// [dayTrailing] beside each day's heading) share it.
class TransactionDayList extends StatelessWidget {
  const new({
    required this.feed,
    required this.accounts,
    required this.categories,
    required this.today,
    required this.onLoadMore,
    this.scheduled = const [],
    this.perspective,
    this.dayTrailing,
    super.key,
  });

  final TransactionsFeedState feed;
  final Map<String, Account> accounts;
  final Map<String, Category> categories;
  final DateTime today;
  final VoidCallback onLoadMore;

  /// The projected occurrences of the same days (newest first), as
  /// transactions ([scheduledEntriesProvider]).
  final List<Transaction> scheduled;

  /// The account whose statement this is ([TransactionRow.perspective]).
  final String? perspective;

  /// What sits beside a day's heading: a statement's balance at the end
  /// of that day.
  final Widget? Function(DateTime day)? dayTrailing;

  @override
  Widget build(BuildContext context) {
    final days = groupEntriesByDay(
      mergeScheduled(feed.items, scheduled, complete: !feed.hasMore),
    );
    final items = <_Item>[
      for (final (i, day) in days.indexed) ...[
        _Heading(day.day, first: i == 0),
        for (final entry in day.items) _Entry(entry),
      ],
      if (feed.hasMore) const _More(),
    ];
    // Where each one went when some came in above it, so it keeps its state.
    final indexes = {for (final (i, item) in items.indexed) item.key: i};
    return SliverList.builder(
      itemCount: items.length,
      findChildIndexCallback: (key) => indexes[key],
      itemBuilder: (context, i) => KeyedSubtree(
        key: items[i].key,
        child: switch (items[i]) {
          final _Heading heading => _heading(context, heading),
          _Entry(:final entry) => _row(context, entry),
          _More() => Padding(
            padding: const EdgeInsets.only(top: MonthraSpacing.x6),
            child: _MoreFooter(feed: feed, onLoad: onLoadMore),
          ),
        },
      ),
    );
  }

  /// A day's section down to its first row: the rows are items of their
  /// own.
  Widget _heading(BuildContext context, _Heading heading) => Padding(
    padding: EdgeInsets.only(top: heading.first ? 0 : MonthraSpacing.x6),
    child: MonthraSection(
      divider: !heading.first,
      title: Semantics(
        header: true,
        child: Text(dayHeading(context, heading.day, today)),
      ),
      trailing: dayTrailing?.call(heading.day),
      child: const SizedBox.shrink(),
    ),
  );

  Widget _row(BuildContext context, ListEntry entry) {
    final (:transaction, :projected) = entry;
    return TransactionRow(
      transaction: transaction,
      accounts: accounts,
      categories: categories,
      today: today,
      perspective: perspective,
      projected: projected,
      onPressed: switch ((projected, transaction.recurrence)) {
        (true, final link?) => () => context.go(AppRoutes.recurrence(link.id)),
        _ => () => showTransactionForm(context, transaction: transaction),
      },
    );
  }
}

/// What the list builds one at a time.
sealed class _Item {
  const new();

  Key get key;
}

final class _Heading extends _Item {
  const new(this.day, {required this.first});

  final DateTime day;

  /// The list's first day has no line nor space above.
  final bool first;

  @override
  Key get key => ValueKey(day);
}

final class _Entry extends _Item {
  const new(this.entry);

  final ListEntry entry;

  @override
  Key get key => ValueKey(entry.transaction.id);
}

final class _More extends _Item {
  const new();

  @override
  Key get key => const ValueKey('more');
}

/// A list kept on screen while another one loads: dimmed, out of reach and
/// read as [label].
class DimmedSliver extends StatelessWidget {
  const new({required this.label, required this.sliver, super.key});

  final String label;
  final Widget sliver;

  @override
  Widget build(BuildContext context) => SliverSemantics(
    container: true,
    label: label,
    liveRegion: true,
    excludeSemantics: true,
    sliver: SliverIgnorePointer(
      sliver: SliverAnimatedOpacity(
        opacity: 0.5,
        duration: MonthraMotion.of(context, MonthraMotion.fast),
        curve: MonthraMotion.curve,
        sliver: sliver,
      ),
    ),
  );
}

/// The end of a list with more to read: "Load more" (spinning while a page
/// comes), or what failed and a retry.
class _MoreFooter extends StatelessWidget {
  const new({required this.feed, required this.onLoad});

  final TransactionsFeedState feed;
  final VoidCallback onLoad;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final failed = feed.moreError != null;
    return Column(
      children: [
        if (failed) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.transactionsLoadMoreError,
              textAlign: TextAlign.center,
              style: theme.textTheme.small.copyWith(
                color: theme.colorScheme.destructive,
              ),
            ),
          ),
          const SizedBox(height: MonthraSpacing.x2),
        ],
        MonthraTapTarget(
          child: ShadButton.outline(
            enabled: !feed.loadingMore,
            onPressed: onLoad,
            child: ButtonLabel(
              failed ? l10n.appRetry : l10n.transactionsLoadMore,
              busy: feed.loadingMore,
            ),
          ),
        ),
      ],
    );
  }
}

/// A list's first load: a few day sections of rows, read as [label].
class TransactionListSkeleton extends StatelessWidget {
  const new({required this.label, this.days = 2, super.key});

  final String label;
  final int days;

  @override
  Widget build(BuildContext context) {
    Widget row() => Padding(
      padding: const EdgeInsets.symmetric(vertical: MonthraSpacing.x2),
      child: Row(
        children: [
          Skeleton(
            width: CategoryIconSize.md.box,
            height: CategoryIconSize.md.box,
            radius: MonthraRadii.mdAll,
          ),
          const SizedBox(width: MonthraSpacing.x3),
          const Expanded(child: SkeletonText(lines: 2)),
          const SizedBox(width: MonthraSpacing.x6),
          const Skeleton(width: 72),
        ],
      ),
    );
    return Semantics(
      container: true,
      label: label,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var day = 0; day < days; day++) ...[
              if (day > 0) const SizedBox(height: MonthraSpacing.x6),
              const Skeleton(width: 120),
              const SizedBox(height: MonthraSpacing.x3),
              for (var i = 0; i < 3; i++) row(),
            ],
          ],
        ),
      ),
    );
  }
}
