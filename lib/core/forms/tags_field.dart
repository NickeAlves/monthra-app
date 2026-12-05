import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Bounds of a list of tags (server `internal/domain/transaction.go`).
abstract final class TagLimits {
  /// Tags on one record.
  static const max = 10;

  /// Characters in one tag.
  static const maxLength = 30;

  /// [raw] as the server stores it: trimmed and lower case; null when
  /// nothing is left.
  static String? normalize(String raw) {
    final tag = raw.trim().toLowerCase();
    return tag.isEmpty ? null : tag;
  }
}

/// The tags of a record: an input where Enter or a comma adds what was
/// typed (trimmed, lower case, once), the tags as buttons that remove
/// them, and [suggestions] (the person's tags, most used first) that match
/// what is typed, one tap to add. Up to [TagLimits.max]; Backspace in the
/// empty input removes the last one. [serverError] is what the server said
/// about the field.
class TagsField extends StatefulWidget {
  const new({
    required this.value,
    required this.onChanged,
    this.suggestions = const [],
    this.serverError,
    this.id = 'tags',
    super.key,
  });

  final List<String> value;
  final ValueChanged<List<String>> onChanged;
  final List<String> suggestions;
  final String? serverError;

  /// The input's id in its `ShadForm`.
  final String id;

  /// Suggestions shown before anything is typed.
  static const int idleSuggestions = 5;

  /// Suggestions shown for what is typed.
  static const int typedSuggestions = 8;

  @override
  State<TagsField> createState() => _TagsFieldState();
}

class _TagsFieldState extends State<TagsField> {
  final TextEditingController _controller = TextEditingController();
  late final FocusNode _focus = FocusNode(onKeyEvent: _onKey);
  late final _CommaSplitter _commas = _CommaSplitter(_add);

  /// The tags as last told to the parent: two commas typed within one
  /// frame both count, before [TagsField.value] comes back rebuilt.
  late List<String> _value = widget.value;

  bool get _full => _value.length >= TagLimits.max;

  @override
  void didUpdateWidget(TagsField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _value = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// [raws] added after the tags there are, each once, up to the cap.
  void _add(Iterable<String> raws) {
    final next = [..._value];
    for (final raw in raws) {
      final tag = TagLimits.normalize(raw);
      if (tag == null || next.contains(tag)) continue;
      if (next.length >= TagLimits.max) break;
      next.add(tag);
    }
    if (next.length != _value.length) _tell(next);
  }

  void _remove(String tag) => _tell([..._value]..remove(tag));

  void _tell(List<String> next) {
    _value = next;
    widget.onChanged(next);
  }

  void _submit(String text) {
    _add([text]);
    _controller.clear();
    setState(() {});
    // Enter adds and stays, for the next tag.
    if (!_full) _focus.requestFocus();
  }

  // The suggestions follow what is typed.
  void _changed(String _) => setState(() {});

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controller.text.isEmpty &&
        _value.isNotEmpty) {
      _remove(_value.last);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  List<String> _matches() {
    if (_full) return const [];
    final typed = TagLimits.normalize(_controller.text) ?? '';
    return widget.suggestions
        .where((s) => !_value.contains(s) && s != typed && s.startsWith(typed))
        .take(
          typed.isEmpty
              ? TagsField.idleSuggestions
              : TagsField.typedSuggestions,
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final matches = _matches();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShadInputFormField(
          id: widget.id,
          controller: _controller,
          focusNode: _focus,
          label: Text(l10n.tagsLabel),
          placeholder: Text(
            _full ? l10n.tagsFull(TagLimits.max) : l10n.tagsPlaceholder,
          ),
          description: Text(l10n.tagsHelp(TagLimits.max)),
          forceErrorText: widget.serverError,
          enabled: !_full,
          maxLength: TagLimits.maxLength,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          // Before the length cap, so a pasted list is split first.
          inputFormatters: [_commas],
          textInputAction: TextInputAction.done,
          autocorrect: false,
          onChanged: _changed,
          onSubmitted: _submit,
          // Enter adds the tag and keeps the keyboard.
          onEditingComplete: () {},
        ),
        if (widget.value.isNotEmpty) ...[
          const SizedBox(height: MonthraSpacing.x2),
          Wrap(
            spacing: MonthraSpacing.x2,
            children: [
              for (final tag in widget.value)
                MonthraTapTarget(
                  child: ShadButton.secondary(
                    size: ShadButtonSize.sm,
                    onPressed: () => _remove(tag),
                    trailing: const Icon(LucideIcons.x300, size: 14),
                    child: ButtonLabel(
                      tag,
                      semanticsLabel: l10n.tagsRemove(tag),
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (matches.isNotEmpty) ...[
          const SizedBox(height: MonthraSpacing.x2),
          Text(
            l10n.tagsSuggested,
            style: theme.textTheme.small.copyWith(
              color: theme.colorScheme.mutedForeground,
            ),
          ),
          Wrap(
            spacing: MonthraSpacing.x2,
            children: [
              for (final tag in matches)
                MonthraTapTarget(
                  child: ShadButton.outline(
                    size: ShadButtonSize.sm,
                    onPressed: () {
                      _add([tag]);
                      _controller.clear();
                      setState(() {});
                    },
                    leading: const Icon(LucideIcons.plus300, size: 14),
                    child: ButtonLabel(tag, semanticsLabel: l10n.tagsAdd(tag)),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Hands what comes before each comma to [onTags] and keeps the text after
/// the last one in the input. It runs before the text reaches the
/// controller: writing the controller from `onChanged` loops in a
/// `ShadInputFormField` (its `didChange` writes the old text back).
class _CommaSplitter extends TextInputFormatter {
  new(this.onTags);

  final void Function(List<String> tags) onTags;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!newValue.text.contains(',')) return newValue;
    final parts = newValue.text.split(',');
    onTags(parts.sublist(0, parts.length - 1));
    final rest = parts.last;
    return TextEditingValue(
      text: rest,
      selection: TextSelection.collapsed(offset: rest.length),
    );
  }
}
