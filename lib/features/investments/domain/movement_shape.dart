import 'package:monthra/features/investments/data/models/investment.dart';

/// A field a movement may carry.
enum MovementField { quantity, price, amount, fees, categoryId }

/// The fields a movement of [type] takes in an investment tracked by
/// [mode] (server `domain.ShapeOf`). The server refuses any other field,
/// even a zero or an empty one, as `invalid`, so a request sends only
/// these; `fees` is the one optional field.
///
/// | type      | units                     | value          |
/// |-----------|---------------------------|----------------|
/// | buy, sell | quantity, amount, fees?   | amount, fees?  |
/// | income    | amount, categoryId        | same           |
/// | fee       | amount                    | same           |
/// | valuation | price                     | amount         |
Set<MovementField> movementShape(MovementType type, InvestmentMode mode) {
  final units = mode == InvestmentMode.units;
  return switch (type) {
    MovementType.buy || MovementType.sell =>
      units
          ? const {
              MovementField.quantity,
              MovementField.amount,
              MovementField.fees,
            }
          : const {MovementField.amount, MovementField.fees},
    MovementType.income => const {
      MovementField.amount,
      MovementField.categoryId,
    },
    MovementType.fee => const {MovementField.amount},
    MovementType.valuation =>
      units ? const {MovementField.price} : const {MovementField.amount},
    MovementType.unknown => const {},
  };
}
