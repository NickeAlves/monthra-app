import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/core/forms/date_field.dart';
import 'package:monthra/core/forms/select_field.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_problem.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/recurrences/domain/recurrence_rule.dart';
import 'package:monthra/features/recurrences/presentation/recurrence_labels.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// How a recurrence ends: never, on a day, or after a number of times
/// (on create only: the server stores it as the last day).
enum RepeatEnd { never, onDay, afterCount }

/// The frequencies the form offers.
const List<RecurrenceFrequency> _frequencies = [
  RecurrenceFrequency.daily,
  RecurrenceFrequency.weekly,
  RecurrenceFrequency.monthly,
  RecurrenceFrequency.yearly,
];

/// The rule of a recurrence in the transaction form: the frequency, every
/// how many of it ([interval], 1-99, the unit after the field), how it
/// ends ([end]: a last day not before [start], or a number of times when
/// [allowCount]), and a preview of the days [rule] gives from [from].
/// [serverError] gives the server's word on a field.
class RepeatFields extends StatelessWidget {
  const new({
    required this.frequency,
    required this.onFrequency,
    required this.interval,
    required this.end,
    required this.onEnd,
    required this.endDate,
    required this.onEndDate,
    required this.count,
    required this.start,
    required this.rule,
    required this.from,
    required this.today,
    required this.onChanged,
    required this.serverError,
    this.allowCount = true,
    super.key,
  });

  final RecurrenceFrequency frequency;
  final ValueChanged<RecurrenceFrequency> onFrequency;
  final TextEditingController interval;
  final RepeatEnd end;
  final ValueChanged<RepeatEnd> onEnd;
  final DateTime? endDate;
  final ValueChanged<DateTime> onEndDate;
  final TextEditingController count;

  /// The earliest last day: the rule's first.
  final DateTime start;

  /// The rule as the fields describe it, for the preview.
  final RecurrenceRule rule;

  /// The first day the preview may show.
  final DateTime from;
  final DateTime today;

  /// After a text field changes (the preview follows it).
  final VoidCallback onChanged;
  final String? Function(String field) serverError;
  final bool allowCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const gap = SizedBox(height: MonthraSpacing.x4);
    final every = int.tryParse(interval.text) ?? 1;
    String? number(String? text, int min, int max) {
      final value = int.tryParse(text ?? '');
      if (value == null) return l10n.fieldError(FieldCode.required);
      if (value < min || value > max) {
        return l10n.fieldError(FieldCode.outOfRange);
      }
      return null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SelectField(
          id: 'frequency',
          label: l10n.transactionFormFrequency,
          value: frequency.name,
          choices: [
            for (final f in _frequencies)
              (id: f.name, child: Text(l10n.recurrenceFrequency(f.name))),
          ],
          serverError: serverError('frequency'),
          onChanged: (id) {
            for (final f in _frequencies) {
              if (f.name == id) onFrequency(f);
            }
          },
        ),
        gap,
        ShadInputFormField(
          id: 'interval',
          controller: interval,
          label: Text(l10n.transactionFormEvery),
          trailing: ExcludeSemantics(
            child: Text(recurrenceUnitLabel(l10n, frequency, every)),
          ),
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(2),
          ],
          forceErrorText: serverError('interval'),
          validator: (text) => number(
            text,
            RecurrenceLimits.minInterval,
            RecurrenceLimits.maxInterval,
          ),
          onChanged: (_) => onChanged(),
        ),
        gap,
        SelectField(
          id: 'end',
          label: l10n.transactionFormEnds,
          value: end.name,
          choices: [
            for (final e in RepeatEnd.values)
              if (allowCount || e != RepeatEnd.afterCount)
                (id: e.name, child: Text(l10n.transactionFormEnd(e.name))),
          ],
          onChanged: (id) {
            for (final e in RepeatEnd.values) {
              if (e.name == id) onEnd(e);
            }
          },
        ),
        if (end == RepeatEnd.onDay && endDate != null) ...[
          gap,
          DateField(
            id: 'endDate',
            label: l10n.transactionFormEndDate,
            value: endDate!,
            serverError: serverError('endDate'),
            validator: (day) => day != null && day.isBefore(start)
                ? l10n.transactionFormEndBeforeStart
                : null,
            onChanged: onEndDate,
          ),
        ],
        if (end == RepeatEnd.afterCount) ...[
          gap,
          ShadInputFormField(
            id: 'count',
            controller: count,
            label: Text(l10n.transactionFormCount),
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            forceErrorText: serverError('count'),
            validator: (text) => number(
              text,
              RecurrenceLimits.minCount,
              RecurrenceLimits.maxCount,
            ),
            onChanged: (_) => onChanged(),
          ),
        ],
        const SizedBox(height: MonthraSpacing.x2),
        _RulePreview(rule: rule, from: from, today: today),
      ],
    );
  }
}

/// The next three days [rule] gives from [from], the last one when it
/// ends (and the rule shows it), and how a day past the 28th falls in
/// shorter months.
class _RulePreview extends StatelessWidget {
  const new({required this.rule, required this.from, required this.today});

  final RecurrenceRule rule;
  final DateTime from;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final format = DisplayFormat.of(context);
    String day(DateTime d) => format.dayShort(d, today: today);
    final next = rule.take(from, 3);
    final String text;
    if (next.isEmpty) {
      text = l10n.transactionFormRuleNone;
    } else {
      final parts = [l10n.transactionFormRulePreview(next.map(day).join(', '))];
      if (rule.end != null) {
        // Past the server's count cap, the last day is not worth walking
        // to: the end shows in its own field.
        final all = rule.take(from, RecurrenceLimits.maxCount + 1);
        if (all.length <= RecurrenceLimits.maxCount && all.length > 3) {
          parts.add(l10n.transactionFormRuleLast(day(all.last)));
        }
      }
      final start = rule.start;
      final clamps = switch (rule.frequency) {
        RecurrenceFrequency.monthly => start.day > 28,
        RecurrenceFrequency.yearly ||
        RecurrenceFrequency.unknown => start.month == 2 && start.day == 29,
        RecurrenceFrequency.daily || RecurrenceFrequency.weekly => false,
      };
      if (clamps) parts.add(l10n.transactionFormShortMonths);
      text = parts.map((p) => p.endsWith('.') ? p : '$p.').join(' ');
    }
    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: theme.textTheme.small.copyWith(
          color: theme.colorScheme.mutedForeground,
        ),
      ),
    );
  }
}
