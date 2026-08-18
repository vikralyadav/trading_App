import '../../../../core/storage/key_value_store.dart';
import '../models/quote_model.dart';

/// Persists the last known book so the app can render real numbers on the very
/// first frame after a cold start, before the feed has printed anything.
abstract class MarketLocalDataSource {
  Future<List<QuoteModel>> readSnapshot();

  Future<void> writeSnapshot(List<QuoteModel> quotes);

  Future<int?> readTickRate();

  Future<void> writeTickRate(int rate);

  Future<void> clear();
}

class MarketLocalDataSourceImpl implements MarketLocalDataSource {
  MarketLocalDataSourceImpl(this._store);

  final KeyValueStore _store;

  @override
  Future<List<QuoteModel>> readSnapshot() async {
    final Map<String, dynamic>? json =
        await _store.readJson(StorageKeys.marketSnapshot);
    if (json == null) return const <QuoteModel>[];
    final List<dynamic> quotes = json['quotes'] as List<dynamic>? ?? <dynamic>[];
    return quotes
        .whereType<Map<String, dynamic>>()
        .map(QuoteModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<void> writeSnapshot(List<QuoteModel> quotes) {
    return _store.writeJson(StorageKeys.marketSnapshot, <String, dynamic>{
      'quotes': quotes.map((QuoteModel q) => q.toJson()).toList(),
    });
  }

  @override
  Future<int?> readTickRate() => _store.readInt(StorageKeys.tickRate);

  @override
  Future<void> writeTickRate(int rate) =>
      _store.writeInt(StorageKeys.tickRate, rate);

  @override
  Future<void> clear() => _store.remove(StorageKeys.marketSnapshot);
}
