import 'package:equatable/equatable.dart';

import 'watchlist.dart';

/// All watchlists plus the one currently on screen. Modelled as a single value
/// object so every mutation is one atomic read-modify-write against storage.
class WatchlistCollection extends Equatable {
  const WatchlistCollection({required this.items, this.selectedId});

  static const WatchlistCollection empty =
      WatchlistCollection(items: <Watchlist>[]);

  final List<Watchlist> items;
  final String? selectedId;

  bool get isEmpty => items.isEmpty;

  Watchlist? get selected {
    for (final Watchlist item in items) {
      if (item.id == selectedId) return item;
    }
    return items.isEmpty ? null : items.first;
  }

  Watchlist? byId(String id) {
    for (final Watchlist item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  bool hasNameConflict(String name, {String? ignoringId}) {
    final String needle = name.trim().toLowerCase();
    return items.any((Watchlist w) =>
        w.id != ignoringId && w.name.trim().toLowerCase() == needle);
  }

  WatchlistCollection copyWith({
    List<Watchlist>? items,
    String? selectedId,
    bool clearSelection = false,
  }) {
    return WatchlistCollection(
      items: items ?? this.items,
      selectedId: clearSelection ? null : (selectedId ?? this.selectedId),
    );
  }

  /// Replaces one watchlist in place, preserving order.
  WatchlistCollection replacing(Watchlist updated) {
    return copyWith(
      items: items
          .map((Watchlist w) => w.id == updated.id ? updated : w)
          .toList(growable: false),
    );
  }

  @override
  List<Object?> get props => <Object?>[items, selectedId];
}
