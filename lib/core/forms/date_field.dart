import 'package:flutter/widgets.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// A civil day picked on a calendar in a popover and written in the UI
/// language (`23 de nov. de 2026`), within the API's months (1900-01 to
/// 2100-12). It always holds a day: picking the one shown keeps it.
/// [serverError] is what the server said about the field; [validator]
/// checks the day before the form sends.
class DateField extends StatelessWidget {
  const new({
    required this.id,
    required this.value,
    required this.onChanged,
    required this.label,
    this.description,
    this.serverError,
    this.validator,
    this.enabled = true,
    super.key,
  });

  /// The field's id in its `ShadForm`.
  final String id;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final String label;
  final String? description;
  final String? serverError;
  final String? Function(DateTime? day)? validator;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final format = DisplayFormat.of(context);
    return Semantics(
      container: true,
      button: true,
      label: label,
      child: ShadDatePickerFormField(
        id: id,
        label: ExcludeSemantics(child: Text(label)),
        description: switch (description) {
          final text? => Text(text),
          null => null,
        },
        initialValue: value,
        forceErrorText: serverError,
        validator: validator,
        enabled: enabled,
        width: double.infinity,
        height: context.monthraDensity.fieldHeight,
        leading: const Icon(LucideIcons.calendar300),
        formatDate: format.day,
        allowDeselection: false,
        closeOnSelection: true,
        initialMonth: value,
        fromMonth: YearMonth.min.firstDay,
        toMonth: YearMonth.max.firstDay,
        captionLayout: ShadCalendarCaptionLayout.dropdown,
        onChanged: (day) {
          if (day != null) onChanged(DateTime(day.year, day.month, day.day));
        },
      ),
    );
  }
}
