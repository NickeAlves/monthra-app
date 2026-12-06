import 'package:flutter/widgets.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/core/forms/select_field.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/accounts/presentation/account_labels.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// "Expense", "Income", "Transfer".
String transactionKindLabel(AppLocalizations l10n, TransactionKind kind) =>
    l10n.transactionKind(kind.name);

/// "Expenses", "Income", "Transfers"; null is every kind ("All").
String transactionKindPluralLabel(
  AppLocalizations l10n,
  TransactionKind? kind,
) => l10n.transactionKindPlural(kind?.name ?? 'all');

/// The glyph of a kind: money out, money in, between accounts.
IconData transactionKindIcon(TransactionKind kind) => switch (kind) {
  TransactionKind.income => LucideIcons.arrowDownLeft300,
  TransactionKind.expense => LucideIcons.arrowUpRight300,
  TransactionKind.transfer ||
  TransactionKind.unknown => LucideIcons.arrowLeftRight300,
};

/// How far a change in a series goes: "Only this one", "This one and the
/// next", "All of them".
String transactionScopeLabel(AppLocalizations l10n, TransactionScope scope) =>
    l10n.transactionScope(scope.wire);

/// A list's heading for [day]: "Today", "Yesterday", "Tomorrow", else the
/// weekday and the day (`Qua., 3 de dez.`), with the year when it is not
/// [today]'s.
String dayHeading(BuildContext context, DateTime day, DateTime today) {
  final l10n = context.l10n;
  final date = DateTime(day.year, day.month, day.day);
  final now = DateTime(today.year, today.month, today.day);
  // Calendar days apart, whatever the clock changes in between.
  final apart = DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  return switch (apart) {
    0 => l10n.dayToday,
    -1 => l10n.dayYesterday,
    1 => l10n.dayTomorrow,
    _ => DisplayFormat.of(
      context,
    ).weekdayDay(date, withYear: date.year != now.year),
  };
}

/// [accounts] as the choices of a `SelectField`: each one's type icon and
/// name, archived ones marked, and the currency when they use more than
/// one.
List<SelectChoice> accountChoices(
  AppLocalizations l10n,
  Iterable<Account> accounts,
) {
  final currencies = {for (final a in accounts) a.currency};
  return [
    for (final account in accounts)
      (
        id: account.id,
        child: SelectChoiceRow(
          icon: accountTypeIcon(account.type),
          text: account.archived
              ? l10n.transactionsFilterArchived(account.name)
              : account.name,
          trailing: currencies.length > 1 ? account.currency.code : null,
        ),
      ),
  ];
}
