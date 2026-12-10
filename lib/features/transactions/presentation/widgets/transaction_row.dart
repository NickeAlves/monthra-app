import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/core/money/money_format.dart';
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
/// the tags; a day after [today] reads "Scheduled", an occurrence a
/// recurrence will still record ([projected]) "Projected".
///
/// Seen from one account ([perspective], an account's statement) the
/// amount is what it moved there ([Transaction.signedFor], in that leg's
/// currency): a transfer keeps the text color with its sign (out `−`, in
/// `+`), and the account's own name leaves the details.
class TransactionRow extends StatelessWidget {
  const new({
    required this.transaction,
    required this.accounts,
    required this.categories,
    required this.today,
    required this.onPressed,
    this.perspective,
    this.projected = false,
    super.key,
  });

  final Transaction transaction;
  final Map<String, Account> accounts;
  final Map<String, Category> categories;
  final DateTime today;
  final VoidCallback onPressed;

  /// The account whose statement shows the row; null in the transactions
  /// list.
  final String? perspective;

  /// Not recorded yet: what a recurrence will record on its day.
  final bool projected;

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

    final perspective = this.perspective;
    // Seen from the transfer's destination, the other leg is what left.
    final incoming =
        perspective != null &&
        t.isTransfer &&
        t.toAccountId == perspective &&
        t.accountId != perspective;
    final toCurrency = t.toCurrency;
    final toAmount = t.toAmount;
    final installment = t.installment;
    final crossCurrency =
        toCurrency != null && toAmount != null && toCurrency != t.currency;
    final details = [
      if (description.isNotEmpty && !t.isTransfer)
        category?.name ?? l10n.transactionsUncategorized,
      if (t.isTransfer)
        l10n.transactionsTransferRoute(
          accountName(t.accountId),
          accountName(t.toAccountId),
        )
      else if (perspective == null)
        accountName(t.accountId),
      if (installment != null)
        l10n.transactionsInstallmentShort(
          installment.number,
          installment.count,
        ),
      if (t.recurrence != null) l10n.transactionsRepeats,
      if (crossCurrency && incoming)
        l10n.transactionsSent(format.money(t.amount, t.currency))
      else if (crossCurrency)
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
      amount: perspective != null && t.isTransfer
          ? t.signedFor(perspective)
          : t.amount,
      currency: perspective == null ? t.currency : t.currencyFor(perspective),
      kind: switch (t.kind) {
        TransactionKind.expense => AmountKind.expense,
        TransactionKind.income => AmountKind.income,
        TransactionKind.transfer ||
        TransactionKind.unknown => AmountKind.neutral,
      },
      sign: perspective != null && t.isTransfer ? MoneySign.always : null,
      badges: [
        if (projected)
          ShadBadge.outline(child: Text(l10n.recurrencesProjected))
        else if (scheduled)
          ShadBadge.outline(child: Text(l10n.transactionsScheduled)),
        if (t.imported) ShadBadge.secondary(child: Text(l10n.accountsImported)),
      ],
      onPressed: onPressed,
    );
  }
}
