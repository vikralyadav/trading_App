part of 'holdings_bloc.dart';

sealed class HoldingsEvent extends Equatable {
  const HoldingsEvent();

  @override
  List<Object?> get props => <Object?>[];
}

class HoldingsStarted extends HoldingsEvent {
  const HoldingsStarted();
}

class HoldingsSortChanged extends HoldingsEvent {
  const HoldingsSortChanged(this.sort);

  final HoldingsSort sort;

  @override
  List<Object?> get props => <Object?>[sort];
}

/// Positions or cash changed (an order filled).
class _HoldingsPortfolioChanged extends HoldingsEvent {
  const _HoldingsPortfolioChanged(this.portfolio);

  final Portfolio portfolio;

  @override
  List<Object?> get props => <Object?>[portfolio];
}

/// The coalesced market flush arrived. Re-ranks and re-totals; the individual
/// rows update themselves from their own per-symbol streams.
class _HoldingsPricesChanged extends HoldingsEvent {
  const _HoldingsPricesChanged(this.prices);

  final Map<String, Quote> prices;

  @override
  List<Object?> get props => <Object?>[prices];
}
