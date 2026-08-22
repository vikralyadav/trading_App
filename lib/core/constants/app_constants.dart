import '../money/money.dart';

class Instrument {
  const Instrument({
    required this.symbol,
    required this.name,
    required this.openingPrice,
  });

  final String symbol;
  final String name;
  final Money openingPrice;
}


class AppConstants {
  const AppConstants._();

  static final List<Instrument> instruments = <Instrument>[
    Instrument(symbol: 'RELIANCE', name: 'Reliance Industries', openingPrice: Money.fromRupees(2945.60)),
    Instrument(symbol: 'TCS', name: 'Tata Consultancy Services', openingPrice: Money.fromRupees(3890.25)),
    Instrument(symbol: 'INFY', name: 'Infosys', openingPrice: Money.fromRupees(1562.40)),
    Instrument(symbol: 'HDFCBANK', name: 'HDFC Bank', openingPrice: Money.fromRupees(1678.90)),
    Instrument(symbol: 'ICICIBANK', name: 'ICICI Bank', openingPrice: Money.fromRupees(1142.75)),
    Instrument(symbol: 'SBIN', name: 'State Bank of India', openingPrice: Money.fromRupees(824.15)),
    Instrument(symbol: 'ITC', name: 'ITC', openingPrice: Money.fromRupees(438.60)),
    Instrument(symbol: 'LT', name: 'Larsen & Toubro', openingPrice: Money.fromRupees(3542.80)),
    Instrument(symbol: 'BHARTIARTL', name: 'Bharti Airtel', openingPrice: Money.fromRupees(1465.30)),
    Instrument(symbol: 'AXISBANK', name: 'Axis Bank', openingPrice: Money.fromRupees(1189.05)),
  ];

  static final List<String> symbols =
      instruments.map((Instrument i) => i.symbol).toList(growable: false);

  static final Map<String, Instrument> instrumentBySymbol = <String, Instrument>{
    for (final Instrument i in instruments) i.symbol: i,
  };

  static String nameOf(String symbol) =>
      instrumentBySymbol[symbol]?.name ?? symbol;

  /// Opening cash in the simulated wallet: ₹5,00,000.
  static const Money openingBalance = Money(50000000);


  static const Duration feedPulse = Duration(milliseconds: 50);


  static const Duration uiFlushInterval = Duration(milliseconds: 50);


  static const int defaultTickRate = 2;
  static const int minTickRate = 1;


  static const int maxTickRate = 20;

  static const double maxTickMovePercent = 0.0022;


  static const double maxDriftFromOpen = 0.08;


  static const Duration snapshotPersistInterval = Duration(seconds: 5);

  static const Duration flashDuration = Duration(milliseconds: 420);
}
