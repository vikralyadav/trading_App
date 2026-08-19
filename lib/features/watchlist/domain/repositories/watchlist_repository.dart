import '../entities/watchlist.dart';

abstract class WatchlistRepository {
  /// Reads from local storage. On a first launch it seeds a default watchlist
  /// so the user never lands on a blank app.
  Future<List<Watchlist>> load();

  Future<String?> loadSelectedId();

  Future<void> save(List<Watchlist> watchlists, String? selectedId);

  Future<void> clear();
}
