import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/watchlist.dart';
import '../../domain/entities/watchlist_collection.dart';
import '../../domain/usecases/watchlist_usecases.dart';

part 'watchlist_event.dart';
part 'watchlist_state.dart';

/// Holds the watchlist collection for the whole app.
///
/// Every handler follows the same shape: call a use case, then fold the result
/// into either a new collection or an error message. The bloc never talks to
/// storage and never builds a `Watchlist` itself.
class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  WatchlistBloc({
    required LoadWatchlists loadWatchlists,
    required CreateWatchlist createWatchlist,
    required RenameWatchlist renameWatchlist,
    required DeleteWatchlist deleteWatchlist,
    required SelectWatchlist selectWatchlist,
    required AddSymbolToWatchlist addSymbol,
    required RemoveSymbolFromWatchlist removeSymbol,
    required ReorderWatchlistSymbols reorderSymbols,
  })  : _loadWatchlists = loadWatchlists,
        _createWatchlist = createWatchlist,
        _renameWatchlist = renameWatchlist,
        _deleteWatchlist = deleteWatchlist,
        _selectWatchlist = selectWatchlist,
        _addSymbol = addSymbol,
        _removeSymbol = removeSymbol,
        _reorderSymbols = reorderSymbols,
        super(const WatchlistState()) {
    on<WatchlistStarted>(_onStarted);
    on<WatchlistCreated>(_onCreated);
    on<WatchlistRenamed>(_onRenamed);
    on<WatchlistDeleted>(_onDeleted);
    on<WatchlistSelected>(_onSelected);
    on<WatchlistSymbolAdded>(_onSymbolAdded);
    on<WatchlistSymbolRemoved>(_onSymbolRemoved);
    on<WatchlistSymbolsReordered>(_onReordered);
    on<WatchlistMessageCleared>(_onMessageCleared);
  }

  final LoadWatchlists _loadWatchlists;
  final CreateWatchlist _createWatchlist;
  final RenameWatchlist _renameWatchlist;
  final DeleteWatchlist _deleteWatchlist;
  final SelectWatchlist _selectWatchlist;
  final AddSymbolToWatchlist _addSymbol;
  final RemoveSymbolFromWatchlist _removeSymbol;
  final ReorderWatchlistSymbols _reorderSymbols;

  Future<void> _onStarted(
    WatchlistStarted event,
    Emitter<WatchlistState> emit,
  ) async {
    emit(state.copyWith(status: WatchlistStatus.loading));
    final Result<WatchlistCollection> result = await _loadWatchlists();
    _apply(result, emit);
  }

  Future<void> _onCreated(
    WatchlistCreated event,
    Emitter<WatchlistState> emit,
  ) async {
    _apply(await _createWatchlist(state.collection, event.name), emit);
  }

  Future<void> _onRenamed(
    WatchlistRenamed event,
    Emitter<WatchlistState> emit,
  ) async {
    _apply(
      await _renameWatchlist(state.collection, event.id, event.name),
      emit,
    );
  }

  Future<void> _onDeleted(
    WatchlistDeleted event,
    Emitter<WatchlistState> emit,
  ) async {
    _apply(await _deleteWatchlist(state.collection, event.id), emit);
  }

  Future<void> _onSelected(
    WatchlistSelected event,
    Emitter<WatchlistState> emit,
  ) async {
    _apply(await _selectWatchlist(state.collection, event.id), emit);
  }

  Future<void> _onSymbolAdded(
    WatchlistSymbolAdded event,
    Emitter<WatchlistState> emit,
  ) async {
    _apply(
      await _addSymbol(state.collection, event.watchlistId, event.symbol),
      emit,
    );
  }

  Future<void> _onSymbolRemoved(
    WatchlistSymbolRemoved event,
    Emitter<WatchlistState> emit,
  ) async {
    _apply(
      await _removeSymbol(state.collection, event.watchlistId, event.symbol),
      emit,
    );
  }

  Future<void> _onReordered(
    WatchlistSymbolsReordered event,
    Emitter<WatchlistState> emit,
  ) async {
    _apply(
      await _reorderSymbols(
        state.collection,
        event.watchlistId,
        event.oldIndex,
        event.newIndex,
      ),
      emit,
    );
  }

  void _onMessageCleared(
    WatchlistMessageCleared event,
    Emitter<WatchlistState> emit,
  ) {
    emit(state.copyWith(clearError: true));
  }

  void _apply(Result<WatchlistCollection> result, Emitter<WatchlistState> emit) {
    result.fold(
      onSuccess: (WatchlistCollection collection) => emit(
        state.copyWith(
          status: WatchlistStatus.ready,
          collection: collection,
          clearError: true,
        ),
      ),
      onFailure: (Failure failure) => emit(
        state.copyWith(
          status: state.status == WatchlistStatus.loading
              ? WatchlistStatus.failure
              : WatchlistStatus.ready,
          errorMessage: failure.message,
        ),
      ),
    );
  }
}
