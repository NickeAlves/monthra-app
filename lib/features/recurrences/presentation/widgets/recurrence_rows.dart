import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/recurrences/presentation/recurrence_labels.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/presentation/transaction_labels.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

AmountKind _amountKind(TransactionKind kind) => switch (kind) {
  TransactionKind.expense => AmountKind.expense,
  TransactionKind.income => AmountKind.income,
  TransactionKind.transfer || TransactionKind.unknown => AmountKind.neutral,
};

Widget _leading(TransactionKind kind, Category? category) =>
    switch ((kind == TransactionKind.transfer, category)) {
      (true, _) => const IconTile(LucideIcons.arrowLeftRight300),
      (false, final category?) => CategoryIcon(icon: category.icon),
      (false, null) => IconTile(transactionKindIcon(kind)),
    };

String _where(
  AppLocalizations l10n,
  Map<String, Account> accounts, {
  required String accountId,
  required String? toAccountId,
  required bool transfer,
}) {
  String name(String? id) =>
      accounts[id]?.name ?? l10n.transactionsUnknownAccount;
  return transfer
      ? l10n.transactionsTransferRoute(name(accountId), name(toAccountId))
      : name(accountId);
}

/// A recurrence as a list row ([TransactionTile]): its category's icon (a
/// transfer's arrows), its title, then the rule, the account (from -> to)
/// and the next day ("Ended on ..." once it ended, in neutral ink), and
/// the amount by kind.
class RecurrenceRow extends StatelessWidget {
  const new({
    required this.recurrence,
    required this.accounts,
    required this.categories,
    required this.today,
    required this.onPressed,
    super.key,
  });

  final Recurrence recurrence;
  final Map<String, Account> accounts;
  final Map<String, Category> categories;
  final DateTime today;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = DisplayFormat.of(context);
    final r = recurrence;
    final category = categories[r.categoryId];
    final next = r.nextDate;
    final end = r.endDate;
    return TransactionTile(
      leading: _leading(r.kind, category),
      title: recurrenceTitle(
        l10n,
        description: r.description.trim(),
        category: category,
        to: accounts[r.toAccountId],
        transfer: r.isTransfer,
      ),
      details: [
        recurrenceRuleOf(context, r),
        _where(
          l10n,
          accounts,
          accountId: r.accountId,
          toAccountId: r.toAccountId,
          transfer: r.isTransfer,
        ),
        if (next != null)
          l10n.recurrencesNext(format.dayShort(next, today: today))
        else if (end != null)
          l10n.recurrencesEndedOn(format.dayShort(end, today: today))
        else
          l10n.recurrencesEnded,
      ].join(' · '),
      amount: r.amount,
      currency: r.currency,
      kind: r.active ? _amountKind(r.kind) : AmountKind.neutral,
      onPressed: onPressed,
    );
  }
}

/// An occurrence a recurrence will create ([UpcomingOccurrence]) as a
/// list row: like a transaction's, marked "Projected", and opening its
/// recurrence.
class UpcomingRow extends StatelessWidget {
  const new({
    required this.occurrence,
    required this.accounts,
    required this.categories,
    required this.onPressed,
    super.key,
  });

  final UpcomingOccurrence occurrence;
  final Map<String, Account> accounts;
  final Map<String, Category> categories;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final o = occurrence;
    final category = categories[o.categoryId];
    final description = o.description.trim();
    return TransactionTile(
      leading: _leading(o.kind, category),
      title: recurrenceTitle(
        l10n,
        description: description,
        category: category,
        to: accounts[o.toAccountId],
        transfer: o.isTransfer,
      ),
      details: [
        if (description.isNotEmpty && !o.isTransfer && category != null)
          category.name,
        _where(
          l10n,
          accounts,
          accountId: o.accountId,
          toAccountId: o.toAccountId,
          transfer: o.isTransfer,
        ),
      ].join(' · '),
      amount: o.amount,
      currency: o.currency,
      kind: _amountKind(o.kind),
      badges: [ShadBadge.outline(child: Text(l10n.recurrencesProjected))],
      onPressed: onPressed,
    );
  }
}
