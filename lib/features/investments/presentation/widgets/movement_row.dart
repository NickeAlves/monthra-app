import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/investments/data/models/investment.dart';
import 'package:monthra/features/investments/domain/fixed_decimal.dart';
import 'package:monthra/features/investments/presentation/investment_labels.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// One movement of an investment: its type, what it recorded (quantity ×
/// unit price and fees, the payout's category, a quote) and its amount.
/// A payout reads as income, a fee as an expense; trades and valuations
/// stay neutral. Opens the movement's form.
class MovementRow extends StatelessWidget {
  const new({
    required this.movement,
    required this.investment,
    required this.category,
    required this.onPressed,
    super.key,
  });

  final Movement movement;
  final Investment investment;

  /// A payout's category, when it is in the list.
  final Category? category;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final format = DisplayFormat.of(context);
    final locale = Localizations.localeOf(context);
    final m = movement;
    final currency = investment.currency;
    final quantity = m.quantityValue;
    final price = m.priceValue;
    final amount = m.amount;
    final fees = m.fees ?? 0;
    final unitPrice = quantity != null && amount != null
        ? TradeMath.priceOf(amount, quantity)
        : null;
    final details = <String>[
      if (quantity != null && unitPrice != null)
        l10n.movementUnitsAt(
          quantity.format(locale),
          unitPrice.formatPrice(currency, locale),
        ),
      if (fees > 0) l10n.movementFees(format.money(fees, currency)),
      if (m.type == MovementType.income)
        category?.name ?? l10n.transactionsUncategorized,
    ];
    final trailing = switch (m.type) {
      MovementType.valuation when price != null => Text(
        price.formatPrice(currency, locale),
        style: theme.textTheme.small.copyWith(
          color: scheme.foreground,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      _ when amount != null => AmountText(
        amount,
        currency: currency,
        alignment: AlignmentDirectional.centerEnd,
        kind: switch (m.type) {
          MovementType.income => AmountKind.income,
          MovementType.fee => AmountKind.expense,
          _ => AmountKind.neutral,
        },
      ),
      _ => const SizedBox.shrink(),
    };
    return TappableRow(
      onPressed: onPressed,
      child: Row(
        children: [
          IconTile(movementTypeIcon(m.type), size: CategoryIconSize.sm),
          const SizedBox(width: MonthraSpacing.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movementTypeLabel(l10n, m.type, investment.mode),
                  style: theme.textTheme.label.copyWith(
                    color: scheme.foreground,
                  ),
                ),
                if (details.isNotEmpty)
                  Text(
                    details.join(' · '),
                    style: theme.textTheme.small.copyWith(
                      color: scheme.mutedForeground,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: MonthraSpacing.x3),
          trailing,
        ],
      ),
    );
  }
}
