import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monthra/app/routes.dart';
import 'package:monthra/core/dates/clock.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/features/accounts/application/accounts_provider.dart';
import 'package:monthra/features/categories/application/categories_provider.dart';
import 'package:monthra/features/dashboard/application/dashboard_providers.dart';
import 'package:monthra/features/recurrences/application/recurrences_providers.dart';
import 'package:monthra/features/transactions/domain/transaction_rules.dart';
import 'package:monthra/features/transactions/presentation/transaction_form.dart';
import 'package:monthra/features/transactions/presentation/transaction_labels.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_day_list.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_row.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// "Coming up": the first [shown] entries of the [upcomingDays] days after
/// today ([upcomingEntriesProvider]), every currency, under small day
/// headings like the recurrences page's: recorded ones dated ahead read
/// "Scheduled" and open their form, the recurrences' projected ones read
/// "Projected" and open their recurrence. "See all" opens the transactions
/// page. It loads, fails and retries on its own, never holding up the
/// dashboard.
class UpcomingSection extends ConsumerWidget {
  const new({super.key});

  /// How many entries show.
  static const int shown = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final state = ref.watch(upcomingEntriesProvider);
    final accounts = ref.watch(accountsProvider).value ?? const [];
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final today = ref.watch(clockProvider)();

    final Widget body;
    if (state.value case final all?) {
      if (all.isEmpty) {
        body = Text(
          l10n.dashboardUpcomingEmpty(upcomingDays),
          style: theme.textTheme.muted.copyWith(color: scheme.mutedForeground),
        );
      } else {
        final days = groupEntriesByDay(all.take(shown));
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, day) in days.indexed) ...[
              Padding(
                padding: EdgeInsets.only(
                  top: i == 0 ? 0 : MonthraSpacing.x4,
                  bottom: MonthraSpacing.x1,
                ),
                child: Semantics(
                  header: true,
                  child: Text(
                    dayHeading(context, day.day, today),
                    style: theme.textTheme.small.copyWith(
                      color: scheme.mutedForeground,
                    ),
                  ),
                ),
              ),
              for (final (:transaction, :projected) in day.items)
                TransactionRow(
                  key: ValueKey(transaction.id),
                  transaction: transaction,
                  accounts: {for (final a in accounts) a.id: a},
                  categories: {for (final c in categories) c.id: c},
                  today: today,
                  projected: projected,
                  onPressed: switch ((projected, transaction.recurrence)) {
                    (true, final link?) => () => context.go(
                      AppRoutes.recurrence(link.id),
                    ),
                    _ => () => unawaited(
                      showTransactionForm(context, transaction: transaction),
                    ),
                  },
                ),
            ],
          ],
        );
      }
    } else if (state.error case final error?) {
      body = ErrorState(
        title: l10n.dashboardUpcomingLoadError,
        message: error is ApiException ? l10n.apiError(error).message : null,
        onRetry: () => ref
          ..invalidate(upcomingBetweenProvider)
          ..invalidate(upcomingEntriesProvider),
        retryLabel: l10n.appRetry,
      );
    } else {
      body = TransactionListSkeleton(
        label: l10n.dashboardUpcomingLoading,
        days: 1,
      );
    }

    return MonthraSection(
      title: Semantics(header: true, child: Text(l10n.dashboardUpcomingTitle)),
      description: Text(l10n.dashboardUpcomingDescription(upcomingDays)),
      trailing: MonthraTapTarget(
        child: ShadButton.link(
          size: ShadButtonSize.sm,
          onPressed: () => context.go(AppRoutes.transactions),
          child: ButtonLabel(l10n.dashboardUpcomingSeeAll),
        ),
      ),
      child: body,
    );
  }
}
