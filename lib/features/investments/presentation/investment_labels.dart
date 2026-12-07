import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/core/money/money_format.dart';
import 'package:monthra/features/investments/data/models/investment.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

String investmentTypeLabel(AppLocalizations l10n, InvestmentType type) =>
    switch (type) {
      InvestmentType.fixedIncome => l10n.investmentTypeFixedIncome,
      InvestmentType.stock => l10n.investmentTypeStock,
      InvestmentType.realEstateFund => l10n.investmentTypeRealEstateFund,
      InvestmentType.etf => l10n.investmentTypeEtf,
      InvestmentType.crypto => l10n.investmentTypeCrypto,
      InvestmentType.fund => l10n.investmentTypeFund,
      InvestmentType.pension => l10n.investmentTypePension,
      InvestmentType.other ||
      InvestmentType.unknown => l10n.investmentTypeOther,
    };

IconData investmentTypeIcon(InvestmentType type) => switch (type) {
  InvestmentType.fixedIncome => LucideIcons.landmark300,
  InvestmentType.stock => LucideIcons.chartCandlestick300,
  InvestmentType.realEstateFund => LucideIcons.building2300,
  InvestmentType.etf => LucideIcons.layers300,
  InvestmentType.crypto => LucideIcons.bitcoin300,
  InvestmentType.fund => LucideIcons.chartPie300,
  InvestmentType.pension => LucideIcons.umbrella300,
  InvestmentType.other ||
  InvestmentType.unknown => LucideIcons.circleDollarSign300,
};

String investmentModeLabel(AppLocalizations l10n, InvestmentMode mode) =>
    switch (mode) {
      InvestmentMode.units => l10n.investmentModeUnits,
      InvestmentMode.value ||
      InvestmentMode.unknown => l10n.investmentModeValue,
    };

/// A movement type's name; a valuation reads "Quote" in units mode.
String movementTypeLabel(
  AppLocalizations l10n,
  MovementType type,
  InvestmentMode mode,
) => switch (type) {
  MovementType.buy => l10n.movementTypeBuy,
  MovementType.sell => l10n.movementTypeSell,
  MovementType.income => l10n.movementTypeIncome,
  MovementType.fee => l10n.movementTypeFee,
  MovementType.valuation when mode == InvestmentMode.units =>
    l10n.movementTypeQuote,
  MovementType.valuation => l10n.movementTypeValuation,
  MovementType.unknown => l10n.movementTypeUnknown,
};

IconData movementTypeIcon(MovementType type) => switch (type) {
  MovementType.buy => LucideIcons.circlePlus300,
  MovementType.sell => LucideIcons.circleMinus300,
  MovementType.income => LucideIcons.coins300,
  MovementType.fee => LucideIcons.receipt300,
  MovementType.valuation => LucideIcons.refreshCw300,
  MovementType.unknown => LucideIcons.circleDollarSign300,
};

/// A return in basis points as `+12,34%`; `—` when there is none (nothing
/// contributed).
String returnLabel(BuildContext context, int? bps) =>
    bps == null ? '—' : DisplayFormat.of(context).signedPercent(bps / 10000);

/// A total return as `+R$ 120,00 · +12,34%`.
String returnLine(
  BuildContext context, {
  required int amount,
  required Currency currency,
  required int? bps,
}) {
  final format = DisplayFormat.of(context);
  final money = format.money(amount, currency, sign: MoneySign.always);
  return '$money · ${returnLabel(context, bps)}';
}

/// The color of a return or a gain: income green above zero, the
/// expense ink below (losses read in ink with their minus, like
/// expenses), muted at zero.
Color gainColor(ShadColorScheme scheme, int amount) => amount > 0
    ? scheme.income
    : amount < 0
    ? scheme.expense
    : scheme.mutedForeground;
