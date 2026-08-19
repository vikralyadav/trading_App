part of 'watchlist_bloc.dart';

sealed class WatchlistEvent extends Equatable {
  const WatchlistEvent();

  @override
  List<Object?> get props => <Object?>[];
}

class WatchlistStarted extends WatchlistEvent {
  const WatchlistStarted();
}

class WatchlistCreated extends WatchlistEvent {
  const WatchlistCreated(this.name);

  final String name;

  @override
  List<Object?> get props => <Object?>[name];
}

class WatchlistRenamed extends WatchlistEvent {
  const WatchlistRenamed({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object?> get props => <Object?>[id, name];
}

class WatchlistDeleted extends WatchlistEvent {
  const WatchlistDeleted(this.id);

  final String id;

  @override
  List<Object?> get props => <Object?>[id];
}

class WatchlistSelected extends WatchlistEvent {
  const WatchlistSelected(this.id);

  final String id;

  @override
  List<Object?> get props => <Object?>[id];
}

class WatchlistSymbolAdded extends WatchlistEvent {
  const WatchlistSymbolAdded({required this.watchlistId, required this.symbol});

  final String watchlistId;
  final String symbol;

  @override
  List<Object?> get props => <Object?>[watchlistId, symbol];
}

class WatchlistSymbolRemoved extends WatchlistEvent {
  const WatchlistSymbolRemoved({
    required this.watchlistId,
    required this.symbol,
  });

  final String watchlistId;
  final String symbol;

  @override
  List<Object?> get props => <Object?>[watchlistId, symbol];
}

/// [newIndex] must already be normalised by the caller for the removal of the
/// dragged row, matching `ReorderableListView.onReorder` semantics.
class WatchlistSymbolsReordered extends WatchlistEvent {
  const WatchlistSymbolsReordered({
    required this.watchlistId,
    required this.oldIndex,
    required this.newIndex,
  });

  final String watchlistId;
  final int oldIndex;
  final int newIndex;

  @override
  List<Object?> get props => <Object?>[watchlistId, oldIndex, newIndex];
}

class WatchlistMessageCleared extends WatchlistEvent {
  const WatchlistMessageCleared();
}
