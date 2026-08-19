import '../../../../core/storage/key_value_store.dart';
import '../models/watchlist_model.dart';

abstract class WatchlistLocalDataSource {
  Future<List<WatchlistModel>> readAll();

  Future<String?> readSelectedId();

  Future<void> write(List<WatchlistModel> watchlists, String? selectedId);

  Future<void> clear();
}

class WatchlistLocalDataSourceImpl implements WatchlistLocalDataSource {
  WatchlistLocalDataSourceImpl(this._store);

  final KeyValueStore _store;

  Map<String, dynamic>? _cache;

  Future<Map<String, dynamic>?> _read() async {
    return _cache ??= await _store.readJson(StorageKeys.watchlists);
  }

  @override
  Future<List<WatchlistModel>> readAll() async {
    final Map<String, dynamic>? json = await _read();
    if (json == null) return const <WatchlistModel>[];
    final List<dynamic> items = json['items'] as List<dynamic>? ?? <dynamic>[];
    return items
        .whereType<Map<String, dynamic>>()
        .map(WatchlistModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<String?> readSelectedId() async {
    final Map<String, dynamic>? json = await _read();
    return json?['selectedId'] as String?;
  }

  @override
  Future<void> write(
    List<WatchlistModel> watchlists,
    String? selectedId,
  ) async {
    final Map<String, dynamic> payload = <String, dynamic>{
      'items': watchlists.map((WatchlistModel w) => w.toJson()).toList(),
      'selectedId': selectedId,
    };
    _cache = payload;
    await _store.writeJson(StorageKeys.watchlists, payload);
  }

  @override
  Future<void> clear() async {
    _cache = null;
    await _store.remove(StorageKeys.watchlists);
  }
}
