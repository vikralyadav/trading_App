import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/money/money.dart';
import '../../../market/domain/entities/quote.dart';
import '../../../market/domain/repositories/market_repository.dart';
import '../../../portfolio/domain/entities/holding.dart';
import '../../../portfolio/domain/entities/portfolio.dart';
import '../../../portfolio/domain/repositories/portfolio_repository.dart';
import '../entities/order_side.dart';
import '../entities/trade_order.dart';
import '../repositories/order_repository.dart';
import 'order_validator.dart';

class PlaceOrderParams {
  const PlaceOrderParams({
    required this.symbol,
    required this.side,
    required this.quantity,
  });

  final String symbol;
  final OrderSide side;
  final int quantity;
}

/// Executes a simulated market order.
///
/// The sequence is deliberate and entirely synchronous up to the write:
///   1. read the LTP once and freeze it — this is the execution price,
///   2. re-validate against the live wallet and holdings,
///   3. move cash and shares,
///   4. append to the order book.
///
/// Nothing is awaited between (1) and (3), so a tick that lands mid-submit can
/// never execute the order at a price the user was not charged for.
class PlaceOrder {
  const PlaceOrder({
    required MarketRepository marketRepository,
    required PortfolioRepository portfolioRepository,
    required OrderRepository orderRepository,
    OrderValidator validator = const OrderValidator(),
  })  : _market = marketRepository,
        _portfolio = portfolioRepository,
        _orders = orderRepository,
        _validator = validator;

  final MarketRepository _market;
  final PortfolioRepository _portfolio;
  final OrderRepository _orders;
  final OrderValidator _validator;

  Future<Result<TradeOrder>> call(PlaceOrderParams params) async {
    final Quote? quote = _market.quoteOf(params.symbol);
    if (quote == null) {
      return const ResultFailure<TradeOrder>(
        MarketDataFailure('No live price for this stock yet. Try again.'),
      );
    }

    final Money executionPrice = quote.lastTradedPrice;
    final Portfolio portfolio = _portfolio.current;
    final Holding? holding = portfolio.holdingOf(params.symbol);

    final ValidationFailure? failure = _validator.check(
      side: params.side,
      symbol: params.symbol,
      quantity: params.quantity,
      lastTradedPrice: executionPrice,
      availableCash: portfolio.cashBalance,
      quantityHeld: holding?.quantity ?? 0,
    );
    if (failure != null) return ResultFailure<TradeOrder>(failure);

    // Booked P&L is measured against the exact cost basis of the shares sold.
    final Money? realisedPnl = params.side.isBuy || holding == null
        ? null
        : (executionPrice * params.quantity) -
            holding.costBasisFor(params.quantity);

    try {
      if (params.side.isBuy) {
        await _portfolio.applyBuy(
          params.symbol,
          params.quantity,
          executionPrice,
        );
      } else {
        await _portfolio.applySell(
          params.symbol,
          params.quantity,
          executionPrice,
        );
      }

      final TradeOrder order = TradeOrder(
        id: _nextOrderId(),
        symbol: params.symbol,
        side: params.side,
        quantity: params.quantity,
        executedPrice: executionPrice,
        placedAt: DateTime.now(),
        realisedPnl: realisedPnl,
      );
      await _orders.record(order);
      return Success<TradeOrder>(order);
    } on Object catch (error) {
      return ResultFailure<TradeOrder>(
        StorageFailure('The order could not be saved: $error'),
      );
    }
  }

  static int _sequence = 0;

  static String _nextOrderId() {
    _sequence += 1;
    final String stamp = DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase();
    return 'ORD-$stamp-${_sequence.toString().padLeft(3, '0')}';
  }
}
