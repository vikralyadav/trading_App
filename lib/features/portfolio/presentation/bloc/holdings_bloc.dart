import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/money/money.dart';
import '../../../market/domain/entities/quote.dart';
import '../../../market/domain/repositories/market_repository.dart';
import '../../domain/entities/holding.dart';
import '../../domain/entities/portfolio.dart';
import '../../domain/entities/portfolio_valuation.dart';
import '../../domain/repositories/portfolio_repository.dart';

part 'holdings_event.dart';
part 'holdings_state.dart';

/// Owns the *ordering* and the *totals* of the holdings screen — not the
/// per-row numbers.
///
/// Each row subscribes to its own symbol and repaints itself, so a tick on
/// RELIANCE does not rebuild the INFY row. This bloc only emits when the
/// ranking or an aggregate actually changes; because the state is an Equatable
/// value, a flush that leaves both untouched is silently dropped by bloc and
/// costs zero rebuilds.
class HoldingsBloc extends Bloc<HoldingsEvent, HoldingsState> {
  HoldingsBloc({
    required PortfolioRepository portfolioRepository,
    required MarketRepository marketRepository,
  })  : _portfolio = portfolioRepository,
        _market = marketRepository,
        super(const HoldingsState()) {
    on<HoldingsStarted>(_onStarted);
    on<HoldingsSortChanged>(_onSortChanged);
    on<_HoldingsPortfolioChanged>(_onPortfolioChanged);
    on<_HoldingsPricesChanged>(_onPricesChanged);
  }

  final PortfolioRepository _portfolio;
  final MarketRepository _market;

  StreamSubscription<Portfolio>? _portfolioSubscription;
  StreamSubscription<Map<String, Quote>>? _pricesSubscription;

  Future<void> _onStarted(
    HoldingsStarted event,
    Emitter<HoldingsState> emit,
  ) async {
    emit(_rebuild(state, _portfolio.current, state.sort));

    await _portfolioSubscription?.cancel();
    _portfolioSubscription = _portfolio.changes.listen(
      (Portfolio portfolio) => add(_HoldingsPortfolioChanged(portfolio)),
    );

    await _pricesSubscription?.cancel();
    _pricesSubscription = _market.updates.listen(
      (Map<String, Quote> prices) => add(_HoldingsPricesChanged(prices)),
    );
  }

  void _onSortChanged(HoldingsSortChanged event, Emitter<HoldingsState> emit) {
    emit(_rebuild(state, _portfolio.current, event.sort));
  }

  void _onPortfolioChanged(
    _HoldingsPortfolioChanged event,
    Emitter<HoldingsState> emit,
  ) {
    emit(_rebuild(state, event.portfolio, state.sort));
  }

  void _onPricesChanged(
    _HoldingsPricesChanged event,
    Emitter<HoldingsState> emit,
  ) {
    if (_portfolio.current.isEmpty) return;
    emit(_rebuild(state, _portfolio.current, state.sort));
  }

  HoldingsState _rebuild(
    HoldingsState previous,
    Portfolio portfolio,
    HoldingsSort sort,
  ) {
    final Map<String, Money> prices = _priceMap();
    final List<Holding> ranked = _rank(portfolio.holdings, prices, sort);
    // Reuse the previous list instance when the ranking has not actually
    // changed. Widgets can then compare by identity in `buildWhen` and skip
    // rebuilding the list on the ~20 flushes a second that only move numbers.
    final List<Holding> stable =
        _sameOrder(previous.holdings, ranked) ? previous.holdings : ranked;
    return previous.copyWith(
      status: HoldingsStatus.ready,
      holdings: stable,
      cashBalance: portfolio.cashBalance,
      valuation: PortfolioValuation.of(ranked, prices),
      sort: sort,
    );
  }

  bool _sameOrder(List<Holding> a, List<Holding> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  Map<String, Money> _priceMap() {
    final Map<String, Quote> book = _market.snapshot;
    return <String, Money>{
      for (final MapEntry<String, Quote> e in book.entries)
        e.key: e.value.lastTradedPrice,
    };
  }

  List<Holding> _rank(
    List<Holding> holdings,
    Map<String, Money> prices,
    HoldingsSort sort,
  ) {
    final List<Holding> sorted = List<Holding>.of(holdings);
    Money priceOf(Holding h) => prices[h.symbol] ?? h.averagePrice;

    switch (sort) {
      case HoldingsSort.symbolAscending:
        sorted.sort((Holding a, Holding b) => a.symbol.compareTo(b.symbol));
      case HoldingsSort.valueDescending:
        sorted.sort(
          (Holding a, Holding b) =>
              b.currentValue(priceOf(b)).compareTo(a.currentValue(priceOf(a))),
        );
      case HoldingsSort.pnlAscending:
        sorted.sort(
          (Holding a, Holding b) =>
              a.unrealisedPnl(priceOf(a)).compareTo(b.unrealisedPnl(priceOf(b))),
        );
      case HoldingsSort.pnlDescending:
        sorted.sort(
          (Holding a, Holding b) =>
              b.unrealisedPnl(priceOf(b)).compareTo(a.unrealisedPnl(priceOf(a))),
        );
    }
    return List<Holding>.unmodifiable(sorted);
  }

  @override
  Future<void> close() async {
    await _portfolioSubscription?.cancel();
    await _pricesSubscription?.cancel();
    return super.close();
  }
}
