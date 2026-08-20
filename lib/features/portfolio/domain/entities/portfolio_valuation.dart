import 'package:equatable/equatable.dart';

import '../../../../core/money/money.dart';
import 'holding.dart';

/// Portfolio totals at one instant.
///
/// Both the summary header and the individual rows are computed from the same
/// price map through the same per-row arithmetic, which is what guarantees the
/// header always equals the sum of the rows on screen.
class PortfolioValuation extends Equatable {
  const PortfolioValuation({
    required this.invested,
    required this.current,
    required this.pnl,
    required this.positionCount,
  });

  factory PortfolioValuation.of(
    List<Holding> holdings,
    Map<String, Money> prices,
  ) {
    Money invested = Money.zero;
    Money current = Money.zero;
    for (final Holding holding in holdings) {
      final Money? price = prices[holding.symbol];
      if (price == null) continue; // No print yet: excluded from both sides.
      invested += holding.investedValue;
      current += holding.currentValue(price);
    }
    return PortfolioValuation(
      invested: invested,
      current: current,
      pnl: current - invested,
      positionCount: holdings.length,
    );
  }

  static const PortfolioValuation empty = PortfolioValuation(
    invested: Money.zero,
    current: Money.zero,
    pnl: Money.zero,
    positionCount: 0,
  );

  final Money invested;
  final Money current;
  final Money pnl;
  final int positionCount;

  @override
  List<Object?> get props =>
      <Object?>[invested, current, pnl, positionCount];

  double get pnlPercent => pnl.percentOf(invested);

  bool get isProfit => pnl.isPositive;
}
