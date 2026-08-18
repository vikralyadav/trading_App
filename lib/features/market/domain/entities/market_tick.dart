import '../../../../core/money/money.dart';

/// One price print emitted by the feed.
class MarketTick {
  const MarketTick({required this.symbol, required this.price});

  final String symbol;
  final Money price;
}
