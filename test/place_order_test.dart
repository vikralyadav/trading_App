import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/error/failure.dart';
import 'package:trading_app/core/error/result.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/features/market/domain/entities/quote.dart';
import 'package:trading_app/features/market/domain/repositories/market_repository.dart';
import 'package:trading_app/features/orders/data/datasources/order_local_data_source.dart';
import 'package:trading_app/features/orders/data/models/trade_order_model.dart';
import 'package:trading_app/features/orders/data/repositories/order_repository_impl.dart';
import 'package:trading_app/features/orders/domain/entities/order_side.dart';
import 'package:trading_app/features/orders/domain/entities/trade_order.dart';
import 'package:trading_app/features/orders/domain/repositories/order_repository.dart';
import 'package:trading_app/features/orders/domain/usecases/place_order.dart';
import 'package:trading_app/features/portfolio/data/datasources/portfolio_local_data_source.dart';
import 'package:trading_app/features/portfolio/data/models/portfolio_model.dart';
import 'package:trading_app/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:trading_app/features/portfolio/domain/repositories/portfolio_repository.dart';

void main() {
  const String symbol = 'RELIANCE';
  late FakeMarketRepository market;
  late PortfolioRepository portfolio;
  late OrderRepository orders;
  late PlaceOrder placeOrder;

  Future<void> setUpWith({required Money price, required Money cash}) async {
    market = FakeMarketRepository(<String, Quote>{
      symbol: Quote(
        symbol: symbol,
        lastTradedPrice: price,
        previousClose: price,
        direction: TickDirection.flat,
        updatedAt: DateTime(2026),
      ),
    });
    portfolio = PortfolioRepositoryImpl(InMemoryPortfolioStore(cash: cash));
    orders = OrderRepositoryImpl(InMemoryOrderStore());
    await portfolio.load();
    await orders.load();
    placeOrder = PlaceOrder(
      marketRepository: market,
      portfolioRepository: portfolio,
      orderRepository: orders,
    );
  }

  test('a buy debits the wallet at the LTP and creates a holding', () async {
    await setUpWith(price: Money.fromRupees(2945.60), cash: Money.fromRupees(100000));

    final Result<TradeOrder> result = await placeOrder(
      const PlaceOrderParams(
        symbol: symbol,
        side: OrderSide.buy,
        quantity: 10,
      ),
    );

    expect(result.isSuccess, isTrue);
    expect(portfolio.current.quantityOf(symbol), 10);
    expect(portfolio.current.cashBalance.paise, 10000000 - 294560 * 10);
    expect(orders.current.single.executedPrice.paise, 294560);
  });

  test('a buy above the balance is rejected and nothing moves', () async {
    await setUpWith(price: Money.fromRupees(1000), cash: Money.fromRupees(1500));

    final Result<TradeOrder> result = await placeOrder(
      const PlaceOrderParams(symbol: symbol, side: OrderSide.buy, quantity: 2),
    );

    expect(result.failureOrNull, isA<ValidationFailure>());
    expect(portfolio.current.cashBalance.paise, 150000);
    expect(portfolio.current.holdings, isEmpty);
    expect(orders.current, isEmpty);
  });

  test('a sell for more than is held is rejected', () async {
    await setUpWith(price: Money.fromRupees(500), cash: Money.fromRupees(10000));
    await placeOrder(
      const PlaceOrderParams(symbol: symbol, side: OrderSide.buy, quantity: 2),
    );

    final Result<TradeOrder> result = await placeOrder(
      const PlaceOrderParams(symbol: symbol, side: OrderSide.sell, quantity: 5),
    );

    expect(result.failureOrNull, isA<ValidationFailure>());
    expect(portfolio.current.quantityOf(symbol), 2);
  });

  test('a sell books realised P&L against the cost basis', () async {
    await setUpWith(price: Money.fromRupees(100), cash: Money.fromRupees(10000));
    await placeOrder(
      const PlaceOrderParams(symbol: symbol, side: OrderSide.buy, quantity: 10),
    );

    market.setPrice(symbol, Money.fromRupees(120));
    final Result<TradeOrder> result = await placeOrder(
      const PlaceOrderParams(symbol: symbol, side: OrderSide.sell, quantity: 4),
    );

    final TradeOrder order = result.valueOrNull!;
    // Sold 4 at 120 against a cost basis of 4 x 100.
    expect(order.realisedPnl!.paise, 8000);
    expect(portfolio.current.quantityOf(symbol), 6);
    expect(portfolio.current.holdingOf(symbol)!.averagePrice.paise, 10000);
  });

  test('zero and negative quantities never execute', () async {
    await setUpWith(price: Money.fromRupees(100), cash: Money.fromRupees(10000));

    for (final int quantity in <int>[0, -5]) {
      final Result<TradeOrder> result = await placeOrder(
        PlaceOrderParams(
          symbol: symbol,
          side: OrderSide.buy,
          quantity: quantity,
        ),
      );
      expect(result.failureOrNull, isA<ValidationFailure>());
    }
    expect(orders.current, isEmpty);
  });

  test('an unknown symbol fails with a market data error', () async {
    await setUpWith(price: Money.fromRupees(100), cash: Money.fromRupees(10000));

    final Result<TradeOrder> result = await placeOrder(
      const PlaceOrderParams(
        symbol: 'NOTLISTED',
        side: OrderSide.buy,
        quantity: 1,
      ),
    );

    expect(result.failureOrNull, isA<MarketDataFailure>());
  });
}

/// Minimal stand-in for the live feed: a book that only changes when the test
/// changes it.
class FakeMarketRepository implements MarketRepository {
  FakeMarketRepository(this._book);

  final Map<String, Quote> _book;

  void setPrice(String symbol, Money price) {
    final Quote existing = _book[symbol]!;
    _book[symbol] = existing.copyWith(lastTradedPrice: price);
  }

  @override
  Map<String, Quote> get snapshot => _book;

  @override
  Quote? quoteOf(String symbol) => _book[symbol];

  @override
  List<String> get symbols => _book.keys.toList();

  @override
  Stream<Quote> watchQuote(String symbol) => const Stream<Quote>.empty();

  @override
  Stream<Map<String, Quote>> get updates =>
      const Stream<Map<String, Quote>>.empty();

  @override
  int get tickRate => 1;

  @override
  bool get isRunning => true;

  @override
  Future<void> initialise() async {}

  @override
  Future<void> setTickRate(int ticksPerSecond) async {}

  @override
  void pause() {}

  @override
  void resume() {}

  @override
  Future<void> persistSnapshot() async {}

  @override
  Future<void> dispose() async {}
}

class InMemoryPortfolioStore implements PortfolioLocalDataSource {
  InMemoryPortfolioStore({required Money cash})
      : _model = PortfolioModel(
          cashPaise: cash.paise,
          holdings: const <HoldingModel>[],
        );

  PortfolioModel? _model;

  @override
  Future<PortfolioModel?> read() async => _model;

  @override
  Future<void> write(PortfolioModel portfolio) async => _model = portfolio;

  @override
  Future<void> clear() async => _model = null;
}

class InMemoryOrderStore implements OrderLocalDataSource {
  List<TradeOrderModel> _orders = const <TradeOrderModel>[];

  @override
  Future<List<TradeOrderModel>> read() async => _orders;

  @override
  Future<void> write(List<TradeOrderModel> orders) async => _orders = orders;

  @override
  Future<void> clear() async => _orders = const <TradeOrderModel>[];
}
