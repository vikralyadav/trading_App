import 'package:equatable/equatable.dart';

import '../../../../core/money/money.dart';

/// One open position.
///
/// The position stores **total invested cost**, not an average price. Average
/// price is derived on read. Keeping the total exact means a sequence of buys
/// at odd prices can never accumulate rounding error into the books; only the
/// displayed average is rounded, and only at the moment it is displayed.
class Holding extends Equatable {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.investedValue,
  });

  final String symbol;
  final int quantity;
  final Money investedValue;

  bool get isEmpty => quantity <= 0;

  Money get averagePrice => investedValue.dividedBy(quantity);

  Money currentValue(Money lastTradedPrice) => lastTradedPrice * quantity;

  Money unrealisedPnl(Money lastTradedPrice) =>
      currentValue(lastTradedPrice) - investedValue;

  double pnlPercent(Money lastTradedPrice) =>
      unrealisedPnl(lastTradedPrice).percentOf(investedValue);

  /// The share of the invested cost attributable to [soldQuantity].
  Money costBasisFor(int soldQuantity) =>
      investedValue.scaled(soldQuantity, quantity);

  Holding buy(int extraQuantity, Money price) => Holding(
        symbol: symbol,
        quantity: quantity + extraQuantity,
        investedValue: investedValue + (price * extraQuantity),
      );

  /// Reduces the position, leaving the average price untouched by removing the
  /// exact proportional cost basis.
  Holding sell(int soldQuantity) {
    final int remaining = quantity - soldQuantity;
    if (remaining <= 0) {
      return Holding(
        symbol: symbol,
        quantity: 0,
        investedValue: Money.zero,
      );
    }
    return Holding(
      symbol: symbol,
      quantity: remaining,
      investedValue: investedValue - costBasisFor(soldQuantity),
    );
  }

  @override
  List<Object?> get props => <Object?>[symbol, quantity, investedValue];
}
