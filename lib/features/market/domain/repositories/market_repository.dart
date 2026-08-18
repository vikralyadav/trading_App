import '../entities/quote.dart';

/// The single source of price data for the whole app.
///
/// Exposes three different read shapes on purpose:
///  * [quoteOf] — a synchronous snapshot, used when an order is priced at the
///    exact moment of submission and as `initialData` for stream builders.
///  * [watchQuote] — a per-symbol stream so a price cell can rebuild itself
///    without touching any other row.
///  * [updates] — one coalesced stream of the whole book, for aggregates such
///    as portfolio totals and P&L sorting.
abstract class MarketRepository {
  List<String> get symbols;

  Map<String, Quote> get snapshot;

  Quote? quoteOf(String symbol);

  Stream<Quote> watchQuote(String symbol);

  Stream<Map<String, Quote>> get updates;

  /// Ticks per second, per instrument.
  int get tickRate;

  bool get isRunning;

  Future<void> initialise();

  Future<void> setTickRate(int ticksPerSecond);

  void pause();

  void resume();

  /// Flush the current book to local storage (called on app pause/detach).
  Future<void> persistSnapshot();

  Future<void> dispose();
}
