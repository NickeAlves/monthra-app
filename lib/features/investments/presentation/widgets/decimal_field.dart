import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:monthra/features/investments/domain/fixed_decimal.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Keeps a quantity or a price as it is typed: digits and one decimal
/// separator (a comma or a point, whatever the language: a keypad's key
/// follows the device's region), at most 11 whole digits and 8 decimal
/// places, as the API takes them. Anything else is refused as typed.
final class DecimalInputFormatter extends TextInputFormatter {
  const new();

  static final RegExp _shape = RegExp(r'^[0-9]{0,11}([.,][0-9]{0,8})?$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => _shape.hasMatch(newValue.text) ? newValue : oldValue;
}

/// A quantity or a unit price ([FixedDecimal]) in a text field with the
/// decimal keypad. [validator] gets the value (null when empty or not a
/// number); [serverError] is what the server said about the field.
class DecimalField extends StatelessWidget {
  const new({
    required this.id,
    required this.controller,
    required this.label,
    this.description,
    this.placeholder,
    this.validator,
    this.serverError,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.textInputAction = TextInputAction.next,
    super.key,
  });

  final String id;
  final TextEditingController controller;
  final String label;
  final String? description;
  final String? placeholder;
  final String? Function(FixedDecimal? value)? validator;
  final String? serverError;
  final ValueChanged<FixedDecimal?>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final TextInputAction textInputAction;

  /// The value [controller] holds, or null.
  static FixedDecimal? valueOf(TextEditingController controller) =>
      FixedDecimal.tryParseInput(controller.text);

  @override
  Widget build(BuildContext context) {
    final validator = this.validator;
    final description = this.description;
    final placeholder = this.placeholder;
    return ShadInputFormField(
      id: id,
      controller: controller,
      autofocus: autofocus,
      label: Text(label),
      description: description == null ? null : Text(description),
      placeholder: placeholder == null ? null : Text(placeholder),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: const [DecimalInputFormatter()],
      textInputAction: textInputAction,
      validator: validator == null
          ? null
          : (text) => validator(FixedDecimal.tryParseInput(text)),
      forceErrorText: serverError,
      onChanged: (text) => onChanged?.call(FixedDecimal.tryParseInput(text)),
      onSubmitted: onSubmitted,
    );
  }
}
