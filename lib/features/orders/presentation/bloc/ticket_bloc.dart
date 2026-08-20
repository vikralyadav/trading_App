import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/money/money.dart';
import '../../../market/domain/entities/quote.dart';
import '../../../market/domain/repositories/market_repository.dart';
import '../../../portfolio/domain/entities/portfolio.dart';
import '../../../portfolio/domain/repositories/portfolio_repository.dart';
import '../../domain/entities/order_side.dart';
import '../../domain/entities/trade_order.dart';
import '../../domain/usecases/order_validator.dart';
import '../../domain/usecases/place_order.dart';

part 'ticket_event.dart';
part 'ticket_state.dart';

/// Drives one Buy/Sell ticket.
///
/// The bloc subscribes to this symbol only — not the whole book — so a busy
/// market costs one rebuild of the price header per flush, and nothing else on
/// the screen is touched.
class TicketBloc extends Bloc<TicketEvent, TicketState> {
  TicketBloc({
    required MarketRepository marketRepository,
    required PortfolioRepository portfolioRepository,
    required PlaceOrder placeOrder,
    required String symbol,
    OrderSide side = OrderSide.buy,
    OrderValidator validator = const OrderValidator(),
  })  : _market = marketRepository,
        _portfolio = portfolioRepository,
        _placeOrder = placeOrder,
        _validator = validator,
        super(TicketState(symbol: symbol, side: side)) {
    on<TicketStarted>(_onStarted);
    on<TicketSideChanged>(_onSideChanged);
    on<TicketQuantityChanged>(_onQuantityChanged);
    on<TicketSubmitted>(_onSubmitted);
    on<_TicketQuoteChanged>(_onQuoteChanged);
    on<_TicketPortfolioChanged>(_onPortfolioChanged);
  }

  final MarketRepository _market;
  final PortfolioRepository _portfolio;
  final PlaceOrder _placeOrder;
  final OrderValidator _validator;

  StreamSubscription<Quote>? _quoteSubscription;
  StreamSubscription<Portfolio>? _portfolioSubscription;

  Future<void> _onStarted(TicketStarted event, Emitter<TicketState> emit) async {
    final Portfolio portfolio = _portfolio.current;
    emit(
      state.copyWith(
        symbol: event.symbol,
        side: event.side,
        quote: _market.quoteOf(event.symbol),
        availableCash: portfolio.cashBalance,
        quantityHeld: portfolio.quantityOf(event.symbol),
      ),
    );

    await _quoteSubscription?.cancel();
    _quoteSubscription = _market
        .watchQuote(event.symbol)
        .listen((Quote quote) => add(_TicketQuoteChanged(quote)));

    await _portfolioSubscription?.cancel();
    _portfolioSubscription = _portfolio.changes.listen(
      (Portfolio portfolio) => add(_TicketPortfolioChanged(portfolio)),
    );
  }

  void _onSideChanged(TicketSideChanged event, Emitter<TicketState> emit) {
    emit(
      _revalidated(
        state.copyWith(side: event.side, clearSubmitError: true),
      ),
    );
  }

  void _onQuantityChanged(
    TicketQuantityChanged event,
    Emitter<TicketState> emit,
  ) {
    final ParsedQuantity parsed = _validator.parseQuantity(event.text);
    final TicketState next = state.copyWith(
      quantityText: event.text,
      quantity: parsed.value,
      clearQuantity: !parsed.isValid,
      validationError: parsed.error,
      clearValidationError: parsed.isValid,
      clearSubmitError: true,
    );
    emit(parsed.isValid ? _revalidated(next) : next);
  }

  void _onQuoteChanged(_TicketQuoteChanged event, Emitter<TicketState> emit) {
    emit(_revalidated(state.copyWith(quote: event.quote)));
  }

  void _onPortfolioChanged(
    _TicketPortfolioChanged event,
    Emitter<TicketState> emit,
  ) {
    emit(
      _revalidated(
        state.copyWith(
          availableCash: event.portfolio.cashBalance,
          quantityHeld: event.portfolio.quantityOf(state.symbol),
        ),
      ),
    );
  }

  Future<void> _onSubmitted(
    TicketSubmitted event,
    Emitter<TicketState> emit,
  ) async {
    final int? quantity = state.quantity;
    if (quantity == null || state.validationError != null) {
      // Belt and braces: the button is disabled in this state anyway.
      emit(_revalidated(state.copyWith(clearSubmitError: true)));
      return;
    }

    emit(state.copyWith(status: TicketStatus.submitting, clearSubmitError: true));

    final Result<TradeOrder> result = await _placeOrder(
      PlaceOrderParams(
        symbol: state.symbol,
        side: state.side,
        quantity: quantity,
      ),
    );

    result.fold(
      onSuccess: (TradeOrder order) => emit(
        state.copyWith(status: TicketStatus.success, placedOrder: order),
      ),
      onFailure: (Failure failure) => emit(
        state.copyWith(
          status: TicketStatus.failure,
          submitError: failure.message,
        ),
      ),
    );
  }

  /// Re-runs the affordability rules whenever anything they depend on moves:
  /// the quantity, the side, the LTP or the wallet.
  TicketState _revalidated(TicketState candidate) {
    final int? quantity = candidate.quantity;
    if (quantity == null || candidate.quote == null) return candidate;

    final ValidationFailure? failure = _validator.check(
      side: candidate.side,
      symbol: candidate.symbol,
      quantity: quantity,
      lastTradedPrice: candidate.lastTradedPrice,
      availableCash: candidate.availableCash,
      quantityHeld: candidate.quantityHeld,
    );

    return candidate.copyWith(
      validationError: failure?.message,
      clearValidationError: failure == null,
      status: candidate.status == TicketStatus.failure
          ? TicketStatus.editing
          : candidate.status,
    );
  }

  @override
  Future<void> close() async {
    await _quoteSubscription?.cancel();
    await _portfolioSubscription?.cancel();
    return super.close();
  }
}
