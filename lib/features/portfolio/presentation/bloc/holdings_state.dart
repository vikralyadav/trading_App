part of 'holdings_bloc.dart';

enum HoldingsStatus { initial, ready }

enum HoldingsSort {
  pnlDescending('P&L: high to low'),
  pnlAscending('P&L: low to high'),
  valueDescending('Value: high to low'),
  symbolAscending('Symbol: A to Z');

  const HoldingsSort(this.label);

  final String label;
}

class HoldingsState extends Equatable {
  const HoldingsState({
    this.status = HoldingsStatus.initial,
    this.holdings = const <Holding>[],
    this.cashBalance = Money.zero,
    this.valuation = PortfolioValuation.empty,
    this.sort = HoldingsSort.pnlDescending,
  });

  final HoldingsStatus status;

  /// Already ranked according to [sort]. The list identity only changes when
  /// the ranking or the positions change, never on every tick.
  final List<Holding> holdings;

  final Money cashBalance;
  final PortfolioValuation valuation;
  final HoldingsSort sort;

  bool get isEmpty => holdings.isEmpty;

  HoldingsState copyWith({
    HoldingsStatus? status,
    List<Holding>? holdings,
    Money? cashBalance,
    PortfolioValuation? valuation,
    HoldingsSort? sort,
  }) {
    return HoldingsState(
      status: status ?? this.status,
      holdings: holdings ?? this.holdings,
      cashBalance: cashBalance ?? this.cashBalance,
      valuation: valuation ?? this.valuation,
      sort: sort ?? this.sort,
    );
  }

  @override
  List<Object?> get props =>
      <Object?>[status, holdings, cashBalance, valuation, sort];
}
