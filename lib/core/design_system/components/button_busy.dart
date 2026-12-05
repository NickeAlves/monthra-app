import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// What assistive technologies read for a button that is working
/// ("Loading"), given once above the app (`MonthraApp`'s builder) so the
/// design system needs no strings of its own. Without it the spinner is
/// still drawn and the button still reads as disabled.
class MonthraBusyLabel extends InheritedWidget {
  const new({required this.label, required super.child, super.key});

  final String label;

  static String? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MonthraBusyLabel>()?.label;

  @override
  bool updateShouldNotify(MonthraBusyLabel oldWidget) =>
      label != oldWidget.label;
}

/// What a button shows while its request runs: an arc in the button's
/// text color, at its icons' size, turning once every [period]; still when
/// the platform asks for less motion. A live region read as
/// [MonthraBusyLabel], so screen readers say the button is working.
///
/// Buttons take it through [ButtonIcon] or `ButtonLabel(busy:)`, not
/// directly.
class ButtonSpinner extends StatefulWidget {
  const new({super.key});

  /// One turn.
  static const period = Duration(milliseconds: 800);

  @override
  State<ButtonSpinner> createState() => _ButtonSpinnerState();
}

class _ButtonSpinnerState extends State<ButtonSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turns = AnimationController(
    vsync: this,
    duration: ButtonSpinner.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turns
        ..stop()
        ..value = 0;
    } else if (!_turns.isAnimating) {
      _turns.repeat();
    }
  }

  @override
  void dispose() {
    _turns.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: MonthraBusyLabel.of(context),
    child: ExcludeSemantics(
      child: RotationTransition(
        turns: _turns,
        child: const Icon(LucideIcons.loaderCircle300),
      ),
    ),
  );
}

/// The leading icon of a button that starts a request (or the icon of an
/// icon button): [icon] at rest, [ButtonSpinner] in its place while
/// [busy], so the button keeps its size. A button without a leading icon
/// puts `busy` on its `ButtonLabel` instead (never on both).
class ButtonIcon extends StatelessWidget {
  const new(this.icon, {this.busy = false, this.semanticLabel, super.key});

  final IconData icon;
  final bool busy;

  /// The name of an icon button, read in both states.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (!busy) return Icon(icon, semanticLabel: semanticLabel);
    final size = IconTheme.of(context).size ?? 16;
    return Semantics(
      label: semanticLabel,
      child: SizedBox.square(dimension: size, child: const ButtonSpinner()),
    );
  }
}
