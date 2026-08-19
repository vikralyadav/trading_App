import 'package:equatable/equatable.dart';

/// A named, ordered list of symbols.
///
/// The list holds symbols only — never prices. Prices live in the market
/// repository, which is what makes two watchlists containing the same stock
/// show identical ticks, and what makes a reorder a pure list operation with no
/// risk of dragging a stale price along with the row.
class Watchlist extends Equatable {
  const Watchlist({
    required this.id,
    required this.name,
    required this.symbols,
  });

  final String id;
  final String name;
  final List<String> symbols;

  bool get isEmpty => symbols.isEmpty;

  bool contains(String symbol) => symbols.contains(symbol);

  Watchlist copyWith({String? name, List<String>? symbols}) => Watchlist(
        id: id,
        name: name ?? this.name,
        symbols: symbols ?? this.symbols,
      );

  Watchlist withSymbolAdded(String symbol) {
    if (symbols.contains(symbol)) return this;
    return copyWith(symbols: <String>[...symbols, symbol]);
  }

  Watchlist withSymbolRemoved(String symbol) {
    if (!symbols.contains(symbol)) return this;
    return copyWith(
      symbols: symbols.where((String s) => s != symbol).toList(growable: false),
    );
  }

  /// [newIndex] is expected to already be normalised for the removal of the
  /// dragged item (see `ReorderableListView` semantics).
  Watchlist withSymbolMoved(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= symbols.length) return this;
    final int target = newIndex.clamp(0, symbols.length - 1);
    if (oldIndex == target) return this;
    final List<String> next = List<String>.of(symbols);
    next.insert(target, next.removeAt(oldIndex));
    return copyWith(symbols: next);
  }

  @override
  List<Object?> get props => <Object?>[id, name, symbols];
}
