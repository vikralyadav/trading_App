import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../entities/watchlist.dart';
import '../entities/watchlist_collection.dart';
import '../repositories/watchlist_repository.dart';

/// Base for every watchlist mutation: apply the change to the collection in
/// memory, then write the whole collection back. Persistence is therefore
/// impossible to forget in a subclass.
abstract class _WatchlistWriteUseCase {
  const _WatchlistWriteUseCase(this.repository);

  final WatchlistRepository repository;

  Future<Result<WatchlistCollection>> commit(
    WatchlistCollection collection,
  ) async {
    try {
      await repository.save(collection.items, collection.selected?.id);
      return Success<WatchlistCollection>(collection);
    } on Object catch (error) {
      return ResultFailure<WatchlistCollection>(
        StorageFailure('Could not save watchlists: $error'),
      );
    }
  }
}

class LoadWatchlists {
  const LoadWatchlists(this._repository);

  final WatchlistRepository _repository;

  Future<Result<WatchlistCollection>> call() async {
    try {
      final List<Watchlist> items = await _repository.load();
      final String? selectedId = await _repository.loadSelectedId();
      return Success<WatchlistCollection>(
        WatchlistCollection(items: items, selectedId: selectedId),
      );
    } on Object catch (error) {
      return ResultFailure<WatchlistCollection>(
        StorageFailure('Could not load watchlists: $error'),
      );
    }
  }
}

class CreateWatchlist extends _WatchlistWriteUseCase {
  const CreateWatchlist(super.repository);

  Future<Result<WatchlistCollection>> call(
    WatchlistCollection collection,
    String name,
  ) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return Future<Result<WatchlistCollection>>.value(
        const ResultFailure<WatchlistCollection>(
          ValidationFailure('Give the watchlist a name.'),
        ),
      );
    }
    if (collection.hasNameConflict(trimmed)) {
      return Future<Result<WatchlistCollection>>.value(
        ResultFailure<WatchlistCollection>(
          ValidationFailure('You already have a watchlist called "$trimmed".'),
        ),
      );
    }
    final Watchlist created = Watchlist(
      id: 'wl_${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      symbols: const <String>[],
    );
    return commit(
      collection.copyWith(
        items: <Watchlist>[...collection.items, created],
        selectedId: created.id,
      ),
    );
  }
}

class RenameWatchlist extends _WatchlistWriteUseCase {
  const RenameWatchlist(super.repository);

  Future<Result<WatchlistCollection>> call(
    WatchlistCollection collection,
    String id,
    String name,
  ) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return Future<Result<WatchlistCollection>>.value(
        const ResultFailure<WatchlistCollection>(
          ValidationFailure('Give the watchlist a name.'),
        ),
      );
    }
    if (collection.hasNameConflict(trimmed, ignoringId: id)) {
      return Future<Result<WatchlistCollection>>.value(
        ResultFailure<WatchlistCollection>(
          ValidationFailure('You already have a watchlist called "$trimmed".'),
        ),
      );
    }
    final Watchlist? target = collection.byId(id);
    if (target == null) return _missing();
    return commit(collection.replacing(target.copyWith(name: trimmed)));
  }
}

class DeleteWatchlist extends _WatchlistWriteUseCase {
  const DeleteWatchlist(super.repository);

  Future<Result<WatchlistCollection>> call(
    WatchlistCollection collection,
    String id,
  ) {
    final List<Watchlist> remaining = collection.items
        .where((Watchlist w) => w.id != id)
        .toList(growable: false);
    final String? nextSelection = collection.selectedId == id
        ? (remaining.isEmpty ? null : remaining.first.id)
        : collection.selectedId;
    return commit(
      WatchlistCollection(items: remaining, selectedId: nextSelection),
    );
  }
}

class SelectWatchlist extends _WatchlistWriteUseCase {
  const SelectWatchlist(super.repository);

  Future<Result<WatchlistCollection>> call(
    WatchlistCollection collection,
    String id,
  ) {
    if (collection.byId(id) == null) return _missing();
    return commit(collection.copyWith(selectedId: id));
  }
}

class AddSymbolToWatchlist extends _WatchlistWriteUseCase {
  const AddSymbolToWatchlist(super.repository);

  Future<Result<WatchlistCollection>> call(
    WatchlistCollection collection,
    String id,
    String symbol,
  ) {
    if (!AppConstants.instrumentBySymbol.containsKey(symbol)) {
      return Future<Result<WatchlistCollection>>.value(
        ResultFailure<WatchlistCollection>(
          ValidationFailure('$symbol is not a tradable symbol.'),
        ),
      );
    }
    final Watchlist? target = collection.byId(id);
    if (target == null) return _missing();
    return commit(collection.replacing(target.withSymbolAdded(symbol)));
  }
}

class RemoveSymbolFromWatchlist extends _WatchlistWriteUseCase {
  const RemoveSymbolFromWatchlist(super.repository);

  Future<Result<WatchlistCollection>> call(
    WatchlistCollection collection,
    String id,
    String symbol,
  ) {
    final Watchlist? target = collection.byId(id);
    if (target == null) return _missing();
    return commit(collection.replacing(target.withSymbolRemoved(symbol)));
  }
}

class ReorderWatchlistSymbols extends _WatchlistWriteUseCase {
  const ReorderWatchlistSymbols(super.repository);

  Future<Result<WatchlistCollection>> call(
    WatchlistCollection collection,
    String id,
    int oldIndex,
    int newIndex,
  ) {
    final Watchlist? target = collection.byId(id);
    if (target == null) return _missing();
    return commit(
      collection.replacing(target.withSymbolMoved(oldIndex, newIndex)),
    );
  }
}

Future<Result<WatchlistCollection>> _missing() {
  return Future<Result<WatchlistCollection>>.value(
    const ResultFailure<WatchlistCollection>(
      ValidationFailure('That watchlist no longer exists.'),
    ),
  );
}
