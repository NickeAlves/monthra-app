import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:monthra/core/forms/late_fills_stub.dart'
    if (dart.library.js_interop) 'package:monthra/core/forms/late_fills_web.dart'
    as impl;

/// The [AutofillGroup] of every account form: leaving the form without
/// sending it saves nothing, and in a browser the values a password manager
/// writes late still reach the fields.
///
/// Flutter's web engine (3.47) stops listening to a form's inputs when the
/// focus leaves the page, which is what a password manager's menu and the
/// blur between two filled fields do (flutter/flutter#174773). What is
/// written then stays in the browser's inputs, and the next focus erases
/// it. Until flutter/flutter#190126 reaches the stable channel, this widget
/// hands those values to the fields; after that an [AutofillGroup] is
/// enough (scripts/smoke-autofill.sh tells). The values are never logged or
/// kept here.
class MonthraAutofillGroup extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => AutofillGroup(
    onDisposeAction: AutofillContextAction.cancel,
    child: _LateFills(child: child),
  );
}

class _LateFills extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_LateFills> createState() => _LateFillsState();
}

class _LateFillsState extends State<_LateFills> {
  late final VoidCallback _stop;

  @override
  void initState() {
    super.initState();
    _stop = impl.listenForFills((name, text) {
      if (mounted) fillField(AutofillGroup.of(context), name, text);
    });
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The browser's `autocomplete` name of each hint the account forms use
/// (the engine's own table, `autofill_hint.dart`).
const Map<String, String> _browserNames = {
  AutofillHints.email: 'email',
  AutofillHints.name: 'name',
  AutofillHints.newPassword: 'new-password',
  AutofillHints.oneTimeCode: 'one-time-code',
  AutofillHints.password: 'current-password',
};

/// Gives [text] to the field of [scope] the browser calls [name], as the
/// engine does with a fill it hears: through the field's formatters and its
/// `onChanged`. A focused field is left alone (the engine still listens to
/// it), and so is one that already has the text.
@visibleForTesting
void fillField(AutofillScope scope, String name, String text) {
  for (final client in scope.autofillClients) {
    if (client is! EditableTextState) continue;
    // The engine names an input after its first hint.
    final hints = client.widget.autofillHints;
    if (hints == null || hints.isEmpty) continue;
    if (_browserNames[hints.first] != name) continue;
    if (client.widget.focusNode.hasFocus) return;
    if (client.textEditingValue.text == text) return;
    client.autofill(
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );
    return;
  }
}
