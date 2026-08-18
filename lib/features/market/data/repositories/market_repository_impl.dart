import 'dart:async';
import 'dart:math';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/money/money.dart';
import '../../domain/entities/market_tick.dart';
import '../../domain/entities/quote.dart';
import '../../domain/repositories/market_repository.dart';
import '../datasources/market_local_data_source.dart';
import '../datasources/mock_market_feed.dart';
import '../models/quote_model.dart';

/// Owns the book and fans it out to the UI.
///
/// The important part of this class is the **decoupling of ingest from
/// delivery**. Ticks are applied to the in-memory book the instant they arrive
/// (so an order submitted at any microsecond is priced at the true LTP), but
/// listeners are only notified once per [AppConstants.uiFlushInterval] with the
/// latest value per symbol. Raising the feed to 200 ticks/sec therefore does
/// not raise the widget rebuild count at all.
class MarketRepositoryImpl implements MarketRepository {
  MarketRepositoryImpl({
    required MockMarketFeed feed,
    required MarketLocalDataSource localDataSource,
    Random? random,
  })  : _feed = feed,
        _local = localDataSource,
        _random = random ?? Random();

  final MockMarketFeed _feed;
  final MarketLocalDataSource _local;
  final Random _random;

  final Map<String, Quote> _book = <String, Quote>{};
  final Map<String, StreamController<Quote>> _channels =
      <String, StreamController<Quote>>{};
  final StreamController<Map<String, Quote>> _bookController =
      StreamController<Map<String, Quote>>.broadcast();
  final Set<String> _dirty = <String>{};

  StreamSubscription<List<MarketTick>>? _feedSubscription;
  Timer? _flushTimer;
  Timer? _persistTimer;
  bool _initialised = false;

  @override
  List<String> get symbols => AppConstants.symbols;

  @override
  Map<String, Quote> get snapshot => Map<String, Quote>.unmodifiable(_book);

  @override
  Quote? quoteOf(String symbol) => _book[symbol];

  @override
  Stream<Quote> watchQuote(String symbol) => _channelFor(symbol).stream;

  @override
  Stream<Map<String, Quote>> get updates => _bookController.stream;

  @override
  int get tickRate => _feed.tickRate;

  @override
  bool get isRunning => _feed.isRunning;

  @override
  Future<void> initialise() async {
    if (_initialised) return;
    _initialised = true;

    await _restoreBook();

    final int? savedRate = await _local.readTickRate();
    _feed.setTickRate(savedRate ?? AppConstants.defaultTickRate);
    _feed.seed(<String, Money>{
      for (final MapEntry<String, Quote> e in _book.entries)
        e.key: e.value.lastTradedPrice,
    });

    _feedSubscription = _feed.ticks.listen(_ingest);
    _flushTimer = Timer.periodic(AppConstants.uiFlushInterval, (_) => _flush());
    _persistTimer = Timer.periodic(
      AppConstants.snapshotPersistInterval,
      (_) => unawaited(persistSnapshot()),
    );
    _feed.start();
  }

  Future<void> _restoreBook() async {
    Map<String, QuoteModel> stored = <String, QuoteModel>{};
    try {
      final List<QuoteModel> models = await _local.readSnapshot();
      stored = <String, QuoteModel>{
        for (final QuoteModel m in models) m.symbol: m,
      };
    } on Object {
      // A broken cache must never block startup — fall back to opening prices.
      stored = <String, QuoteModel>{};
    }

    final DateTime now = DateTime.now();
    for (final Instrument instrument in AppConstants.instruments) {
      final QuoteModel? model = stored[instrument.symbol];
      if (model != null) {
        _book[instrument.symbol] = model.toEntity();
        continue;
      }
      // First ever launch: derive a previous close a little either side of the
      // opening price so the market opens with a realistic mix of gainers and
      // losers instead of ten flat rows.
      final double gap = (_random.nextDouble() * 2 - 1) * 0.015;
      final Money previousClose =
          Money((instrument.openingPrice.paise * (1 - gap)).round());
      _book[instrument.symbol] = Quote(
        symbol: instrument.symbol,
        lastTradedPrice: instrument.openingPrice,
        previousClose: previousClose,
        direction: TickDirection.flat,
        updatedAt: now,
      );
    }
  }

  void _ingest(List<MarketTick> batch) {
    for (final MarketTick tick in batch) {
      final Quote? previous = _book[tick.symbol];
      if (previous == null) continue;
      if (previous.lastTradedPrice == tick.price) continue;

      _book[tick.symbol] = previous.copyWith(
        lastTradedPrice: tick.price,
        direction: tick.price > previous.lastTradedPrice
            ? TickDirection.up
            : TickDirection.down,
        updatedAt: DateTime.now(),
      );
      _dirty.add(tick.symbol);
    }
  }

  void _flush() {
    if (_dirty.isEmpty) return;
    for (final String symbol in _dirty) {
      final StreamController<Quote>? channel = _channels[symbol];
      final Quote? quote = _book[symbol];
      // Only push to symbols something is actually listening to.
      if (channel != null && channel.hasListener && quote != null) {
        channel.add(quote);
      }
    }
    _dirty.clear();
    if (_bookController.hasListener) {
      _bookController.add(snapshot);
    }
  }

  StreamController<Quote> _channelFor(String symbol) {
    return _channels.putIfAbsent(
      symbol,
      () => StreamController<Quote>.broadcast(),
    );
  }

  @override
  Future<void> setTickRate(int ticksPerSecond) async {
    _feed.setTickRate(ticksPerSecond);
    await _local.writeTickRate(_feed.tickRate);
  }

  @override
  void pause() => _feed.stop();

  @override
  void resume() => _feed.start();

  @override
  Future<void> persistSnapshot() async {
    if (_book.isEmpty) return;
    await _local.writeSnapshot(
      _book.values.map(QuoteModel.fromEntity).toList(growable: false),
    );
  }

  @override
  Future<void> dispose() async {
    _flushTimer?.cancel();
    _persistTimer?.cancel();
    await _feedSubscription?.cancel();
    await _feed.dispose();
    for (final StreamController<Quote> c in _channels.values) {
      await c.close();
    }
    _channels.clear();
    await _bookController.close();
  }
}
