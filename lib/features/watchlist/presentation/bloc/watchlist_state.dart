part of 'watchlist_bloc.dart';

enum WatchlistStatus { initial, loading, ready, failure }

class WatchlistState extends Equatable {
  const WatchlistState({
    this.status = WatchlistStatus.initial,
    this.collection = WatchlistCollection.empty,
    this.errorMessage,
  });

  final WatchlistStatus status;
  final WatchlistCollection collection;

  /// Transient, user-facing problem (duplicate name, storage error). Cleared
  /// once shown.
  final String? errorMessage;

  List<Watchlist> get watchlists => collection.items;

  Watchlist? get selected => collection.selected;

  WatchlistState copyWith({
    WatchlistStatus? status,
    WatchlistCollection? collection,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WatchlistState(
      status: status ?? this.status,
      collection: collection ?? this.collection,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, collection, errorMessage];
}
