import '../../../../core/money/money.dart';

class MarketTick {
  const MarketTick({required this.symbol, required this.price});

  final String symbol;
  final Money price;
}
