import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Buttons pressed (held in that state) and working (a request running):
/// the spinner takes the icon's place, or sits before a label without one.
/// Shown in the catalog and in the design-system goldens.
class ButtonStatesSample extends StatefulWidget {
  const new({super.key});

  @override
  State<ButtonStatesSample> createState() => _ButtonStatesSampleState();
}

class _ButtonStatesSampleState extends State<ButtonStatesSample> {
  late final List<ShadStatesController> _pressed = [
    for (var i = 0; i < 3; i++) ShadStatesController({ShadState.pressed}),
  ];

  @override
  void dispose() {
    for (final controller in _pressed) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void noop() {}
    return Wrap(
      spacing: MonthraSpacing.x2,
      runSpacing: MonthraSpacing.x2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        MonthraTapTarget(
          child: ShadButton(
            statesController: _pressed[0],
            onPressed: noop,
            child: const ButtonLabel('Pressed'),
          ),
        ),
        MonthraTapTarget(
          child: ShadButton.outline(
            statesController: _pressed[1],
            onPressed: noop,
            child: const ButtonLabel('Pressed'),
          ),
        ),
        MonthraTapTarget(
          child: ShadButton.destructive(
            statesController: _pressed[2],
            onPressed: noop,
            child: const ButtonLabel('Pressed'),
          ),
        ),
        const MonthraTapTarget(
          child: ShadButton(
            enabled: false,
            child: ButtonLabel('Salvar', busy: true),
          ),
        ),
        const MonthraTapTarget(
          child: ShadButton.destructive(
            enabled: false,
            leading: ButtonIcon(LucideIcons.trash2300, busy: true),
            child: ButtonLabel('Excluir'),
          ),
        ),
        const MonthraTapTarget(
          child: ShadIconButton.outline(
            enabled: false,
            icon: ButtonIcon(
              LucideIcons.refreshCw300,
              busy: true,
              semanticLabel: 'Atualizar',
            ),
          ),
        ),
      ],
    );
  }
}
