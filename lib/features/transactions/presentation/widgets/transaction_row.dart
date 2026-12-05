import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/presentation/transaction_labels.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// A transaction as a list row ([TransactionTile]): the category's icon
/// (a transfer's arrows), the description (else the category or "Transfer"),
/// then the category, the account (from -> to for a transfer), the
/// installment, "Repeats", what a transfer between currencies added and
/// the tags; a day after [today] reads "Scheduled".
class TransactionRow extends StatelessWidget {
  const new({
    required this.transaction,
    required this.accounts,
    required this.categories,
    required this.today,
    required this.onPressed,
    super.key,
  });

  final Transaction transaction;
  final Map<String, Account> accounts;
  final Map<String, Category> categories;
  final DateTime today;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = DisplayFormat.of(context);
    final t = transaction;
    final category = categories[t.categoryId];
    String accountName(String? id) =>
        accounts[id]?.name ?? l10n.transactionsUnknownAccount;

    final description = t.description.trim();
    final String title;
    if (description.isNotEmpty) {
      title = description;
    } else if (t.isTransfer) {
      title = transactionKindLabel(l10n, TransactionKind.transfer);
    } else {
      title = category?.name ?? l10n.transactionsUncategorized;
    }

    final toCurrency = t.toCurrency;
    final toAmount = t.toAmount;
    final installment = t.installment;
    final details = [
      if (description.isNotEmpty && !t.isTransfer)
        category?.name ?? l10n.transactionsUncategorized,
      if (t.isTransfer)
        l10n.transactionsTransferRoute(
          accountName(t.accountId),
          accountName(t.toAccountId),
        )
      else
        accountName(t.accountId),
      if (installment != null)
        l10n.transactionsInstallmentShort(
          installment.number,
          installment.count,
        ),
      if (t.recurrence != null) l10n.transactionsRepeats,
      if (toCurrency != null && toAmount != null && toCurrency != t.currency)
        l10n.transactionsReceived(format.money(toAmount, toCurrency)),
      if (t.tags.isNotEmpty) t.tags.map((tag) => '#$tag').join(' '),
    ].join(' · ');

    final day = DateTime(t.date.year, t.date.month, t.date.day);
    final scheduled = day.isAfter(DateTime(today.year, today.month, today.day));

    return TransactionTile(
      leading: switch ((t.isTransfer, category)) {
        (true, _) => const IconTile(LucideIcons.arrowLeftRight300),
        (false, final category?) => CategoryIcon(icon: category.icon),
        (false, null) => IconTile(transactionKindIcon(t.kind)),
      },
      title: title,
      details: details,
      amount: t.amount,
      currency: t.currency,
      kind: switch (t.kind) {
        TransactionKind.expense => AmountKind.expense,
        TransactionKind.income => AmountKind.income,
        TransactionKind.transfer ||
        TransactionKind.unknown => AmountKind.neutral,
      },
      badges: [
        if (scheduled)
          ShadBadge.outline(child: Text(l10n.transactionsScheduled)),
        if (t.imported) ShadBadge.secondary(child: Text(l10n.accountsImported)),
      ],
      onPressed: onPressed,
    );
  }
}
