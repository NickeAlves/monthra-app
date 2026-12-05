import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/components/amount_text.dart';
import 'package:monthra/core/design_system/components/tappable_row.dart';
import 'package:monthra/core/design_system/tokens/spacing.dart';
import 'package:monthra/core/design_system/tokens/typography.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/core/money/money_format.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// A transaction in a list (§4.3): its mark ([leading]: a `CategoryIcon`,
/// or an `IconTile` for a transfer), what it was ([title]), where and how
/// ([details]: the account, the installment, the tags), and the amount,
/// signed and colored by [kind]. [badges] sit after the details
/// ("Scheduled", "Imported"). The row reads as one node and [onPressed]
/// opens the transaction.
///
/// Under [stackBelow] times the text scale the amount goes below the
/// title, so a large text size on a narrow screen squeezes neither.
class TransactionTile extends StatelessWidget {
  const new({
    required this.leading,
    required this.title,
    required this.amount,
    required this.currency,
    required this.kind,
    required this.onPressed,
    this.details,
    this.badges = const [],
    this.sign,
    super.key,
  });

  final Widget leading;
  final String title;

  /// In minor units of [currency]: positive, or signed for
  /// [AmountKind.neutral].
  final int amount;
  final Currency currency;
  final AmountKind kind;

  /// Overrides the sign [kind] gives ([AmountText.sign]): a transfer seen
  /// from one account always shows whether it went out or came in.
  final MoneySign? sign;
  final VoidCallback onPressed;
  final String? details;
  final List<Widget> badges;

  /// The row's width (at 1x text) under which the amount goes below the
  /// title.
  static const double stackBelow = 300;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final details = this.details;
    final value = AmountText(
      amount,
      currency: currency,
      kind: kind,
      sign: sign,
      alignment: AlignmentDirectional.centerEnd,
    );
    return TappableRow(
      onPressed: onPressed,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.textScalerOf(context).scale(1);
          final stacked = constraints.maxWidth < stackBelow * scale;
          return Row(
            children: [
              leading,
              const SizedBox(width: MonthraSpacing.x3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: stacked ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.label.copyWith(
                        color: scheme.foreground,
                      ),
                    ),
                    if (details != null || badges.isNotEmpty)
                      Wrap(
                        spacing: MonthraSpacing.x2,
                        runSpacing: MonthraSpacing.x1,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (details != null)
                            Text(
                              details,
                              style: theme.textTheme.caption.copyWith(
                                color: scheme.mutedForeground,
                              ),
                            ),
                          ...badges,
                        ],
                      ),
                    if (stacked) ...[
                      const SizedBox(height: MonthraSpacing.x1),
                      value,
                    ],
                  ],
                ),
              ),
              if (!stacked) ...[
                const SizedBox(width: MonthraSpacing.x3),
                value,
              ],
            ],
          );
        },
      ),
    );
  }
}
