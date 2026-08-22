import 'package:equatable/equatable.dart';

import '../../../../core/money/money.dart';
import 'holding.dart';


class Portfolio extends Equatable {
  const Portfolio({required this.cashBalance, required this.holdings});

  final Money cashBalance;
  final List<Holding> holdings;

  bool get isEmpty => holdings.isEmpty;

  Holding? holdingOf(String symbol) {
    for (final Holding holding in holdings) {
      if (holding.symbol == symbol) return holding;
    }
    return null;
  }

  int quantityOf(String symbol) => holdingOf(symbol)?.quantity ?? 0;

  Money get investedValue => holdings.fold(
        Money.zero,
        (Money total, Holding h) => total + h.investedValue,
      );

  Portfolio copyWith({Money? cashBalance, List<Holding>? holdings}) => Portfolio(
        cashBalance: cashBalance ?? this.cashBalance,
        holdings: holdings ?? this.holdings,
      );

  Portfolio withBuy(String symbol, int quantity, Money price) {
    final Money cost = price * quantity;
    final Holding? existing = holdingOf(symbol);
    final List<Holding> next = existing == null
        ? <Holding>[
            ...holdings,
            Holding(
              symbol: symbol,
              quantity: quantity,
              investedValue: cost,
            ),
          ]
        : holdings
            .map((Holding h) => h.symbol == symbol ? h.buy(quantity, price) : h)
            .toList(growable: false);
    return Portfolio(cashBalance: cashBalance - cost, holdings: next);
  }

  Portfolio withSell(String symbol, int quantity, Money price) {
    final Holding? existing = holdingOf(symbol);
    if (existing == null) return this;
    final Money proceeds = price * quantity;
    final Holding reduced = existing.sell(quantity);
    final List<Holding> next = reduced.isEmpty
        ? holdings.where((Holding h) => h.symbol != symbol).toList(growable: false)
        : holdings
            .map((Holding h) => h.symbol == symbol ? reduced : h)
            .toList(growable: false);
    return Portfolio(cashBalance: cashBalance + proceeds, holdings: next);
  }

  @override
  List<Object?> get props => <Object?>[cashBalance, holdings];
}
