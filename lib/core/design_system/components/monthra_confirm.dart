import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/components/button_label.dart';
import 'package:monthra/core/design_system/components/tap_target.dart';
import 'package:monthra/core/design_system/tokens/spacing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Asks before an action that is hard to take back (signing other devices
/// out, leaving recovery codes unsaved): [title], [description], and two
/// buttons, [cancelLabel] (first, the safe way out) and [confirmLabel]
/// (destructive when [destructive]). True only when confirmed: Esc, the
/// barrier (labeled [barrierLabel]) and cancel all answer false. Labels
/// come translated from the caller (core has no strings).
Future<bool> showMonthraConfirm(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  required String cancelLabel,
  required String barrierLabel,
  String? description,
  bool destructive = false,
}) async {
  final confirmed = await showShadDialog<bool>(
    context: context,
    barrierLabel: barrierLabel,
    builder: (context) {
      void confirm() => Navigator.of(context).pop(true);
      void cancel() => Navigator.of(context).pop(false);
      return Semantics(
        role: SemanticsRole.alertDialog,
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: ShadDialog.alert(
          title: Text(title),
          description: description == null ? null : Text(description),
          actions: [
            MonthraTapTarget(
              child: ShadButton.outline(
                onPressed: cancel,
                child: ButtonLabel(cancelLabel),
              ),
            ),
            if (destructive)
              MonthraTapTarget(
                child: ShadButton.destructive(
                  onPressed: confirm,
                  child: ButtonLabel(confirmLabel),
                ),
              )
            else
              MonthraTapTarget(
                child: ShadButton(
                  onPressed: confirm,
                  child: ButtonLabel(confirmLabel),
                ),
              ),
          ],
        ),
      );
    },
  );
  return confirmed ?? false;
}

/// One answer of [showMonthraChoice].
typedef MonthraChoiceOption<T> = ({T value, String label});

/// Asks which of [options] to take (how far a change in a series goes):
/// [title], [description], the options as full-width buttons stacked in
/// the order given (destructive when [destructive]), and [cancelLabel].
/// Answers the option picked, or null when cancelled (Esc, the barrier
/// labeled [barrierLabel], the cancel button). Labels come translated from
/// the caller.
Future<T?> showMonthraChoice<T extends Object>(
  BuildContext context, {
  required String title,
  required List<MonthraChoiceOption<T>> options,
  required String cancelLabel,
  required String barrierLabel,
  String? description,
  bool destructive = false,
}) => showShadDialog<T>(
  context: context,
  barrierLabel: barrierLabel,
  builder: (context) {
    Widget option(MonthraChoiceOption<T> option) {
      void pick() => Navigator.of(context).pop(option.value);
      final label = ButtonLabel(option.label);
      return Padding(
        padding: const EdgeInsets.only(bottom: MonthraSpacing.x2),
        child: MonthraTapTarget(
          child: destructive
              ? ShadButton.destructive(
                  width: double.infinity,
                  onPressed: pick,
                  child: label,
                )
              : ShadButton.outline(
                  width: double.infinity,
                  onPressed: pick,
                  child: label,
                ),
        ),
      );
    }

    return Semantics(
      role: SemanticsRole.alertDialog,
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: ShadDialog.alert(
        title: Text(title),
        description: description == null ? null : Text(description),
        actions: [
          MonthraTapTarget(
            child: ShadButton.ghost(
              onPressed: () => Navigator.of(context).pop(),
              child: ButtonLabel(cancelLabel),
            ),
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.only(top: MonthraSpacing.x2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final o in options) option(o)],
          ),
        ),
      ),
    );
  },
);
