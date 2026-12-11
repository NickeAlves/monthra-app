import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/charts/chart_pointer.dart';
import 'package:monthra/core/design_system/charts/chart_scale.dart';
import 'package:monthra/core/design_system/charts/chart_style.dart';
import 'package:monthra/core/design_system/color_utils.dart';
import 'package:monthra/core/design_system/tokens/motion.dart';
import 'package:monthra/core/design_system/tokens/radii.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// One series of a [MonthraBarChart]: a bar in every group.
@immutable
final class BarSeries {
  const new({required this.name, required this.color, required this.values});

  /// Read in the tooltip (`Income`).
  final String name;
  final Color color;

  /// One per group; negative values hang below zero.
  final List<double> values;
}

/// Groups of side-by-side bars over [labels] (months, say), on a value
/// axis with round ticks and thin horizontal lines only. The [highlight]ed
/// group's label reads stronger. Anywhere over the chart, the pointer or
/// the finger picks the nearest group: one tooltip lists every series'
/// value ([formatValue]) and the other groups dim, following a hover or a
/// drag from group to group ([ChartPointer]); the axis writes [formatAxis].
///
/// Its height is fixed, so it can sit in an `IntrinsicHeight` row. The bars
/// are a picture: assistive technologies read [semanticLabel].
class MonthraBarChart extends StatefulWidget {
  const new({
    required this.labels,
    required this.series,
    required this.semanticLabel,
    required this.formatAxis,
    required this.formatValue,
    this.highlight,
    this.height = 220,
    this.barWidth = 6,
    super.key,
  });

  final List<String> labels;
  final List<BarSeries> series;
  final String semanticLabel;
  final String Function(double value) formatAxis;
  final String Function(double value) formatValue;
  final int? highlight;
  final double height;

  /// Each bar's width; a group holds one per series, side by side.
  final double barWidth;

  /// How much of their color the groups away from the pointer keep.
  static const double dimmedAlpha = 0.35;

  @override
  State<MonthraBarChart> createState() => _MonthraBarChartState();
}

class _MonthraBarChartState extends State<MonthraBarChart> with ChartPointer {
  /// The group under [position], in the plot's coordinates (fl_chart
  /// reports them right of the value axis): the groups share that width
  /// evenly (spaceAround), so the nearest one is the slot the pointer is in.
  int? _groupAt(Offset? position) {
    final count = widget.labels.length;
    final width = (context.size?.width ?? 0) - ChartStyle.axisWidth;
    if (position == null || count == 0 || width <= 0) return null;
    return (position.dx / (width / count)).floor().clamp(0, count - 1);
  }

  double _valueOf(BarSeries line, int group) =>
      group < line.values.length ? line.values[group] : 0;

  @override
  Widget build(BuildContext context) {
    final MonthraBarChart(
      :labels,
      :series,
      :semanticLabel,
      :formatAxis,
      :formatValue,
      :highlight,
      :height,
      :barWidth,
    ) = widget;
    final focused = this.focused;
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final style = ChartStyle.of(theme);
    final scale = ChartScale.fit([for (final s in series) ...s.values]);
    final colors = [
      // Charts sit on the page, in sections.
      for (final s in series) ensureContrast(s.color, scheme.background),
    ];
    // Its own layer: the page around it repaints without redrawing it.
    return RepaintBoundary(
      child: Semantics(
        container: true,
        image: true,
        label: semanticLabel,
        child: ExcludeSemantics(
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: ChartStyle.maxTextScale,
            child: SizedBox(
              height: height,
              child: BarChart(
                BarChartData(
                  minY: scale.min,
                  maxY: scale.max,
                  alignment: BarChartAlignment.spaceAround,
                  gridData: style.grid(scale),
                  borderData: FlBorderData(show: false),
                  titlesData: style.titles(
                    scale: scale,
                    formatAxis: formatAxis,
                    labels: labels,
                    highlight: highlight,
                  ),
                  barTouchData: BarTouchData(
                    handleBuiltInTouches: false,
                    touchCallback: (event, _) =>
                        onPointer(event, _groupAt(event.localPosition)),
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => scheme.popover,
                      tooltipBorder: BorderSide(color: scheme.border),
                      tooltipBorderRadius: MonthraRadii.smAll,
                      tooltipPadding: ChartStyle.tooltipPadding,
                      fitInsideHorizontally: true,
                      fitInsideVertically: true,
                      maxContentWidth: ChartStyle.tooltipMaxWidth,
                      // One tooltip per group, over its tallest bar, with
                      // every series.
                      getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                          BarTooltipItem(
                            labels[groupIndex],
                            style.tooltipLabel,
                            children: [
                              for (final line in series)
                                TextSpan(
                                  text: _tooltipLine(line, groupIndex),
                                  style: style.tooltipValue,
                                ),
                            ],
                          ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < labels.length; i++)
                      BarChartGroupData(
                        x: i,
                        barsSpace: barWidth / 3,
                        showingTooltipIndicators: [
                          if (i == focused && series.isNotEmpty)
                            _tallest(series, i),
                        ],
                        barRods: [
                          for (final (s, line) in series.indexed)
                            BarChartRodData(
                              toY: _valueOf(line, i),
                              color: focused == null || focused == i
                                  ? colors[s]
                                  : colors[s].withValues(
                                      alpha:
                                          colors[s].a *
                                          MonthraBarChart.dimmedAlpha,
                                    ),
                              width: barWidth,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(1),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
                duration: MonthraMotion.of(context, MonthraMotion.slow),
                curve: MonthraMotion.curve,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// One series' line in the tooltip (`Income R$ 8.500`).
  String _tooltipLine(BarSeries line, int group) =>
      '\n${line.name} ${widget.formatValue(_valueOf(line, group))}';

  /// The series whose bar rises highest in [group] (the tooltip sits on it).
  int _tallest(List<BarSeries> series, int group) {
    var best = 0;
    for (var s = 1; s < series.length; s++) {
      if (_valueOf(series[s], group) > _valueOf(series[best], group)) best = s;
    }
    return best;
  }
}
