import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/components/button_busy.dart';

/// The label of a `ShadButton`: one line that shortens with an ellipsis
/// when space runs out (large text sizes, narrow screens) instead of
/// overflowing. The button puts its child straight into a `Row`, so this
/// can be [Flexible]; assistive technologies still read the whole text.
///
/// [busy] is for a button without a leading icon that starts a request:
/// a [ButtonSpinner] then sits before the text, which moves aside into the
/// button's padding by half the spinner and gap each, so the button keeps
/// its width (a button with a leading icon uses `ButtonIcon(busy:)`).
class ButtonLabel extends StatelessWidget {
  const new(this.text, {this.semanticsLabel, this.busy = false, super.key});

  final String text;

  /// What assistive technologies read instead of [text], when the short
  /// text needs its context ("Sign out" -> "Sign out Chrome on macOS").
  final String? semanticsLabel;

  /// Whether the button's request is running.
  final bool busy;

  /// The space between the spinner and the text while [busy]. With the
  /// 14 px spinner it takes 10 px of each side's 14 px padding.
  static const double busyGap = 6;

  /// The spinner's size while [busy]: a little under the icons', so the
  /// regular button keeps 4 px between it and the border.
  static const double busySpinnerSize = 14;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      semanticsLabel: semanticsLabel,
    );
    if (!busy) return Flexible(child: label);
    const shift = (busySpinnerSize + busyGap) / 2;
    final sign = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return Flexible(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Moved when painted only: the layout, and so the button's width,
          // stays the text's.
          Transform.translate(offset: Offset(sign * shift, 0), child: label),
          PositionedDirectional(
            start: -shift,
            top: 0,
            bottom: 0,
            child: Center(
              child: SizedBox.square(
                dimension: busySpinnerSize,
                child: IconTheme.merge(
                  data: const IconThemeData(size: busySpinnerSize),
                  child: const ButtonSpinner(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
