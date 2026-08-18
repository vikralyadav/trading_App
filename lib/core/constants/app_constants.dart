import '../money/money.dart';

/// A tradable instrument in the simulated universe.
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

/// Static, compile-time configuration for the simulator.
class AppConstants {
  const AppConstants._();

  /// The 10 instruments used across every screen of the app.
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

  // ---- Mock feed tuning -------------------------------------------------

  /// How often the generator wakes up. Every instrument gets at most one tick
  /// per pulse, so the pulse also caps the theoretical maximum tick rate.
  static const Duration feedPulse = Duration(milliseconds: 50);

  /// How often the repository pushes accumulated ticks to the UI. Decoupling
  /// this from the feed rate is what keeps the UI at 60fps when the feed is
  /// stressed: the feed can run at 20 ticks/sec/symbol while widgets rebuild
  /// at most 20 times/sec.
  static const Duration uiFlushInterval = Duration(milliseconds: 50);

  /// Default ticks per second, per instrument.
  static const int defaultTickRate = 2;
  static const int minTickRate = 1;

  /// 20/sec/symbol = 200 ticks/sec across the board — well past the 5/sec
  /// stress target in the brief.
  static const int maxTickRate = 20;

  /// Largest single-tick move, as a fraction of the last price.
  static const double maxTickMovePercent = 0.0022;

  /// How far a price is allowed to wander from its opening price before mean
  /// reversion pulls it back.
  static const double maxDriftFromOpen = 0.08;

  /// Debounce for writing the price snapshot to disk.
  static const Duration snapshotPersistInterval = Duration(seconds: 5);

  static const Duration flashDuration = Duration(milliseconds: 420);
}
