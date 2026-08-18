import 'dart:async';
import 'dart:math';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/money/money.dart';
import '../../domain/entities/market_tick.dart';

/// Generates a synthetic market.
///
/// Design notes:
///  * The generator wakes up once per [AppConstants.feedPulse] and decides, per
///    instrument, whether it prints. The probability is derived from the
///    configured rate, so ticks arrive irregularly like a real feed rather than
///    on a metronome — but the long-run rate is exactly what was asked for.
///  * Ticks are emitted in **batches** (one event per pulse). A batch of 10 is
///    one stream event instead of 10, which is what keeps 200 ticks/sec cheap.
///  * The walk is a bounded random walk with mean reversion toward the opening
///    price, so prices stay in a believable band over long sessions.
class MockMarketFeed {
  MockMarketFeed({Random? random})
      : _random = random ?? Random(),
        _tickRate = AppConstants.defaultTickRate;

  final Random _random;
  final Map<String, int> _pricePaise = <String, int>{};
  final Map<String, int> _openPaise = <String, int>{};
  final StreamController<List<MarketTick>> _controller =
      StreamController<List<MarketTick>>.broadcast();

  Timer? _timer;
  int _tickRate;

  Stream<List<MarketTick>> get ticks => _controller.stream;

  int get tickRate => _tickRate;

  bool get isRunning => _timer != null;

  /// Seeds the generator. [seed] normally comes from the persisted snapshot so
  /// a restart resumes where the last session stopped.
  void seed(Map<String, Money> seed) {
    for (final Instrument instrument in AppConstants.instruments) {
      final Money price = seed[instrument.symbol] ?? instrument.openingPrice;
      _pricePaise[instrument.symbol] = price.paise;
      _openPaise[instrument.symbol] = instrument.openingPrice.paise;
    }
  }

  void setTickRate(int ticksPerSecond) {
    _tickRate = ticksPerSecond.clamp(
      AppConstants.minTickRate,
      AppConstants.maxTickRate,
    );
  }

  void start() {
    if (_timer != null) return;
    _timer = Timer.periodic(AppConstants.feedPulse, (_) => _pulse());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> dispose() async {
    stop();
    await _controller.close();
  }

  void _pulse() {
    if (_controller.isClosed || !_controller.hasListener) return;

    // Probability that a given instrument prints on this pulse.
    final double pulsesPerSecond = 1000 / AppConstants.feedPulse.inMilliseconds;
    final double probability = (_tickRate / pulsesPerSecond).clamp(0.0, 1.0);

    final List<MarketTick> batch = <MarketTick>[];
    for (final String symbol in AppConstants.symbols) {
      if (_random.nextDouble() > probability) continue;
      batch.add(MarketTick(symbol: symbol, price: Money(_next(symbol))));
    }
    if (batch.isNotEmpty) _controller.add(batch);
  }

  int _next(String symbol) {
    final int current = _pricePaise[symbol]!;
    final int open = _openPaise[symbol]!;

    // Random component: -maxMove..+maxMove of the last price.
    final double noise =
        (_random.nextDouble() * 2 - 1) * AppConstants.maxTickMovePercent;

    // Mean reversion: the further the price has drifted from the open, the
    // harder it is pulled back. Keeps the walk from running away over hours.
    final double drift = (open - current) / open;
    final double pull = drift.abs() > AppConstants.maxDriftFromOpen
        ? drift * 0.45
        : drift * 0.08;

    int delta = (current * (noise + pull)).round();
    // Never print a zero-move tick: a tick that changes nothing is noise in the
    // UI (no flash, wasted rebuild).
    if (delta == 0) delta = _random.nextBool() ? 5 : -5;

    final int next = max(100, current + delta); // floor at ₹1.00
    _pricePaise[symbol] = next;
    return next;
  }
}
