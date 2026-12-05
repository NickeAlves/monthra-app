import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The phone bar's main action (§4.4, the "FAB"): an ink circle with a
/// plus, between the bar's destinations, read as "New transaction".
class NewTransactionButton extends StatelessWidget {
  const new({required this.onPressed, super.key});

  final VoidCallback onPressed;

  /// The circle's side: past the 44 px target, so it needs no
  /// `MonthraTapTarget`.
  static const double size = 48;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: MonthraSpacing.x2),
    child: ShadIconButton(
      width: size,
      height: size,
      decoration: const ShadDecoration(
        border: ShadBorder(radius: MonthraRadii.pillAll),
      ),
      onPressed: onPressed,
      icon: Icon(
        LucideIcons.plus300,
        size: 22,
        semanticLabel: context.l10n.shellNewTransaction,
      ),
    ),
  );
}
