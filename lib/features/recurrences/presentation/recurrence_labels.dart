import 'package:flutter/widgets.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/l10n/l10n.dart';

/// How often a rule repeats: "Every month", "Every 2 weeks".
String recurrenceEveryLabel(
  AppLocalizations l10n,
  RecurrenceFrequency frequency,
  int interval,
) => switch (frequency) {
  RecurrenceFrequency.daily => l10n.recurrenceEveryDay(interval),
  RecurrenceFrequency.weekly => l10n.recurrenceEveryWeek(interval),
  RecurrenceFrequency.monthly => l10n.recurrenceEveryMonth(interval),
  RecurrenceFrequency.yearly ||
  RecurrenceFrequency.unknown => l10n.recurrenceEveryYear(interval),
};

/// The unit after the form's interval: "month", "months".
String recurrenceUnitLabel(
  AppLocalizations l10n,
  RecurrenceFrequency frequency,
  int interval,
) => switch (frequency) {
  RecurrenceFrequency.daily => l10n.recurrenceUnitDays(interval),
  RecurrenceFrequency.weekly => l10n.recurrenceUnitWeeks(interval),
  RecurrenceFrequency.monthly => l10n.recurrenceUnitMonths(interval),
  RecurrenceFrequency.yearly ||
  RecurrenceFrequency.unknown => l10n.recurrenceUnitYears(interval),
};

/// A rule in words, from its frequency, interval and [start]: "Every day",
/// "Every week · Friday", "Every 2 months · day 10", "Every year · Mar 5".
String recurrenceRuleLabel(
  BuildContext context, {
  required RecurrenceFrequency frequency,
  required int interval,
  required DateTime start,
}) {
  final l10n = context.l10n;
  final format = DisplayFormat.of(context);
  final every = recurrenceEveryLabel(l10n, frequency, interval);
  final anchor = switch (frequency) {
    RecurrenceFrequency.daily => null,
    RecurrenceFrequency.weekly => format.weekday(start),
    RecurrenceFrequency.monthly => l10n.recurrenceOnDay(start.day),
    RecurrenceFrequency.yearly ||
    RecurrenceFrequency.unknown => format.dayMonth(start),
  };
  return anchor == null ? every : '$every · $anchor';
}

/// [recurrence]'s rule in words (see [recurrenceRuleLabel]).
String recurrenceRuleOf(BuildContext context, Recurrence recurrence) =>
    recurrenceRuleLabel(
      context,
      frequency: recurrence.frequency,
      interval: recurrence.interval,
      start: recurrence.startDate,
    );

/// What a recurrence (or its occurrence) is called: its description, else
/// its category's name, else, for a transfer, where it goes.
String recurrenceTitle(
  AppLocalizations l10n, {
  required String description,
  required Category? category,
  required Account? to,
  required bool transfer,
}) {
  if (description.isNotEmpty) return description;
  if (!transfer && category != null) return category.name;
  if (transfer && to != null) return l10n.recurrenceTransferTitle(to.name);
  return l10n.transactionKind(transfer ? 'transfer' : 'other');
}
