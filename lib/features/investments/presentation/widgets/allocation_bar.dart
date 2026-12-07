import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/features/investments/data/models/investment.dart';
import 'package:monthra/features/investments/presentation/investment_labels.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// A portfolio's split by type: one bar of ranked greens (`chartRamp`,
/// the largest first) and a legend with each type's share. Past five
/// types, the smallest fold into "Others" in `chartMuted`. The bar is
/// decorative; the legend reads every share as text.
class AllocationBar extends StatelessWidget {
  const new({required this.parts, super.key});

  /// Each type's share (0 to 1), largest first.
  final List<({InvestmentType type, double share})> parts;

  /// How many parts get a color of their own.
  static const int maxParts = 5;

  static const double height = 8;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final format = DisplayFormat.of(context);
    final ramp = scheme.chartRamp;
    final folded = parts.length > maxParts;
    final shown = folded ? parts.take(maxParts - 1).toList() : parts;
    final rest = folded
        ? parts.skip(maxParts - 1).fold<double>(0, (sum, p) => sum + p.share)
        : 0.0;
    final slices = <({String label, double share, Color color})>[
      for (final (i, p) in shown.indexed)
        (
          label: investmentTypeLabel(l10n, p.type),
          share: p.share,
          color: ramp[i % ramp.length],
        ),
      if (folded)
        (
          label: l10n.investmentsAllocationOthers,
          share: rest,
          color: scheme.chartMuted,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(height / 2),
            child: SizedBox(
              height: height,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, s) in slices.indexed) ...[
                    if (i > 0) const SizedBox(width: 2),
                    Expanded(
                      // At least a sliver, so a tiny share still shows.
                      flex: (s.share * 1000).round().clamp(4, 1000),
                      child: ColoredBox(color: s.color),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: MonthraSpacing.x3),
        Wrap(
          spacing: MonthraSpacing.x4,
          runSpacing: MonthraSpacing.x2,
          children: [
            for (final s in slices)
              MergeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: SizedBox.square(
                        dimension: 8,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: s.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: MonthraSpacing.x2),
                    Text(
                      s.label,
                      style: theme.textTheme.small.copyWith(
                        color: scheme.foreground,
                      ),
                    ),
                    const SizedBox(width: MonthraSpacing.x1),
                    Text(
                      format.percent(s.share),
                      style: theme.textTheme.small.copyWith(
                        color: scheme.mutedForeground,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
