import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/watchlist.dart';
import '../../domain/repositories/watchlist_repository.dart';
import '../datasources/watchlist_local_data_source.dart';
import '../models/watchlist_model.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  WatchlistRepositoryImpl(this._local);

  final WatchlistLocalDataSource _local;

  @override
  Future<List<Watchlist>> load() async {
    final List<WatchlistModel> models = await _local.readAll();
    if (models.isEmpty) {
      final List<Watchlist> seeded = _seed();
      await save(seeded, seeded.first.id);
      return seeded;
    }
    return models
        .map((WatchlistModel m) => m.toEntity())
        .map(_dropUnknownSymbols)
        .toList(growable: false);
  }

  @override
  Future<String?> loadSelectedId() => _local.readSelectedId();

  @override
  Future<void> save(List<Watchlist> watchlists, String? selectedId) {
    return _local.write(
      watchlists.map(WatchlistModel.fromEntity).toList(growable: false),
      selectedId,
    );
  }

  @override
  Future<void> clear() => _local.clear();

  /// Guards against a stored watchlist referencing an instrument that no longer
  /// exists in the universe (e.g. after a delisting).
  Watchlist _dropUnknownSymbols(Watchlist watchlist) {
    final List<String> valid = watchlist.symbols
        .where(AppConstants.instrumentBySymbol.containsKey)
        .toList(growable: false);
    return valid.length == watchlist.symbols.length
        ? watchlist
        : watchlist.copyWith(symbols: valid);
  }

  List<Watchlist> _seed() {
    final DateTime now = DateTime.now();
    return <Watchlist>[
      Watchlist(
        id: 'wl_${now.microsecondsSinceEpoch}',
        name: 'My Watchlist',
        symbols: const <String>['RELIANCE', 'TCS', 'INFY', 'HDFCBANK'],
      ),
    ];
  }
}
