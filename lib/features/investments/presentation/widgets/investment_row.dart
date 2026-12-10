import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/features/investments/data/models/investment.dart';
import 'package:monthra/features/investments/presentation/investment_labels.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// One investment in the portfolio: its type icon, name and ticker, what
/// it holds (quantity at the last quote, or the last valuation's day),
/// its value and its return. A closed position says so. Opens its page.
class InvestmentRow extends StatelessWidget {
  const new({required this.investment, required this.onPressed, super.key});

  final Investment investment;
  final VoidCallback onPressed;

  /// The row's width (at 1x text) under which the figures go below the
  /// name.
  static const double stackBelow = 340;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context);
    final format = DisplayFormat.of(context);
    final i = investment;
    final p = i.position;
    final muted = theme.textTheme.small.copyWith(color: scheme.mutedForeground);
    final quantity = p.quantityValue;
    final price = p.priceValue;
    final valuedOn = p.valuedOn;
    final detail = switch (i.mode) {
      _ when p.isClosed => l10n.investmentClosed,
      InvestmentMode.units when quantity != null && price != null =>
        l10n.investmentUnitsAt(
          quantity.format(locale),
          price.formatPrice(i.currency, locale),
        ),
      InvestmentMode.units when quantity != null => l10n.investmentUnits(
        quantity.format(locale),
      ),
      _ when valuedOn != null => l10n.investmentValuedOn(format.day(valuedOn)),
      _ => l10n.investmentNoValuation,
    };
    final title = [i.name, ?i.ticker].join(' · ');
    Widget figures({required bool end}) => Column(
      crossAxisAlignment: end
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AmountText(
          p.value,
          currency: i.currency,
          alignment: end
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
        ),
        Text(
          returnLabel(context, p.returnBps),
          style: theme.textTheme.small.copyWith(
            color: gainColor(scheme, p.totalReturn),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
    return TappableRow(
      onPressed: onPressed,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.textScalerOf(context).scale(1);
          final stacked = constraints.maxWidth < stackBelow * scale;
          final text = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.label.copyWith(color: scheme.foreground),
              ),
              Text(detail, style: muted),
            ],
          );
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconTile(investmentTypeIcon(i.type)),
              const SizedBox(width: MonthraSpacing.x3),
              Expanded(
                child: stacked
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          text,
                          const SizedBox(height: MonthraSpacing.x1),
                          figures(end: false),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: text),
                          const SizedBox(width: MonthraSpacing.x3),
                          figures(end: true),
                        ],
                      ),
              ),
              const SizedBox(width: MonthraSpacing.x2),
              Padding(
                padding: const EdgeInsets.only(top: MonthraSpacing.x1),
                child: ExcludeSemantics(
                  child: Icon(
                    LucideIcons.chevronRight300,
                    size: 16,
                    color: scheme.mutedForeground,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
