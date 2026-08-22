import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/features/portfolio/domain/entities/holding.dart';
import 'package:trading_app/features/portfolio/domain/entities/portfolio.dart';
import 'package:trading_app/features/portfolio/domain/entities/portfolio_valuation.dart';

void main() {
  const String symbol = 'RELIANCE';

  group('Holding', () {
    test('averaging two buys keeps the total cost exact', () {
      Holding holding = Holding(
        symbol: symbol,
        quantity: 3,
        investedValue: Money.fromRupees(100.11) * 3,
      );
      holding = holding.buy(2, Money.fromRupees(110.07));

      expect(holding.quantity, 5);
      expect(holding.investedValue.paise, 10011 * 3 + 11007 * 2);
      // 52047 paise over 5 shares = 10409.4, rounded to the nearest paisa.
      expect(holding.investedValue.paise, 52047);
      expect(holding.averagePrice.paise, 10409);
    });

    test('a partial sell leaves the average price untouched', () {
      final Holding holding = Holding(
        symbol: symbol,
        quantity: 10,
        investedValue: Money.fromRupees(1000),
      );
      final Holding reduced = holding.sell(3);

      expect(reduced.quantity, 7);
      expect(reduced.averagePrice, holding.averagePrice);
      expect(reduced.investedValue.paise, 70000);
    });

    test('selling everything empties the position', () {
      final Holding holding = Holding(
        symbol: symbol,
        quantity: 4,
        investedValue: Money.fromRupees(400),
      );
      expect(holding.sell(4).isEmpty, isTrue);
      expect(holding.sell(9).isEmpty, isTrue);
    });

    test('P&L is measured against invested cost', () {
      final Holding holding = Holding(
        symbol: symbol,
        quantity: 10,
        investedValue: Money.fromRupees(1000),
      );
      expect(
        holding.unrealisedPnl(Money.fromRupees(110)).paise,
        Money.fromRupees(100).paise,
      );
      expect(holding.pnlPercent(Money.fromRupees(110)), closeTo(10, 0.0001));
    });
  });

  group('Portfolio', () {
    final Portfolio opening = Portfolio(
      cashBalance: Money.fromRupees(10000),
      holdings: const <Holding>[],
    );

    test('a buy debits cash and creates the position', () {
      final Portfolio after = opening.withBuy(symbol, 2, Money.fromRupees(150.25));
      expect(after.cashBalance.paise, 1000000 - 30050);
      expect(after.quantityOf(symbol), 2);
    });

    test('a sell to zero removes the row entirely', () {
      final Portfolio bought =
          opening.withBuy(symbol, 2, Money.fromRupees(150.25));
      final Portfolio sold =
          bought.withSell(symbol, 2, Money.fromRupees(151));
      expect(sold.holdings, isEmpty);
      expect(sold.cashBalance.paise, 1000000 - 30050 + 30200);
    });
  });

  group('PortfolioValuation', () {
    test('totals equal the sum of the individual rows', () {
      final List<Holding> holdings = <Holding>[
        Holding(
          symbol: 'TCS',
          quantity: 3,
          investedValue: Money.fromRupees(3000),
        ),
        Holding(
          symbol: 'INFY',
          quantity: 7,
          investedValue: Money.fromRupees(7000),
        ),
      ];
      final Map<String, Money> prices = <String, Money>{
        'TCS': Money.fromRupees(1100.33),
        'INFY': Money.fromRupees(950.10),
      };

      final PortfolioValuation valuation =
          PortfolioValuation.of(holdings, prices);

      Money rowSum = Money.zero;
      for (final Holding holding in holdings) {
        rowSum += holding.currentValue(prices[holding.symbol]!);
      }
      expect(valuation.current, rowSum);
      expect(valuation.invested.paise, 1000000);
      expect(valuation.pnl, rowSum - Money.fromRupees(10000));
    });

    test('a stock with no print yet is excluded from both sides', () {
      final PortfolioValuation valuation = PortfolioValuation.of(
        <Holding>[
          Holding(
            symbol: 'LT',
            quantity: 1,
            investedValue: Money.fromRupees(500),
          ),
        ],
        const <String, Money>{},
      );
      expect(valuation.invested, Money.zero);
      expect(valuation.current, Money.zero);
    });
  });
}
