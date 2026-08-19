import '../../domain/entities/watchlist.dart';

class WatchlistModel {
  const WatchlistModel({
    required this.id,
    required this.name,
    required this.symbols,
  });

  factory WatchlistModel.fromEntity(Watchlist entity) => WatchlistModel(
        id: entity.id,
        name: entity.name,
        symbols: entity.symbols,
      );

  factory WatchlistModel.fromJson(Map<String, dynamic> json) => WatchlistModel(
        id: json['id'] as String,
        name: json['name'] as String,
        symbols: (json['symbols'] as List<dynamic>? ?? <dynamic>[])
            .whereType<String>()
            .toList(growable: false),
      );

  final String id;
  final String name;
  final List<String> symbols;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'symbols': symbols,
      };

  Watchlist toEntity() => Watchlist(id: id, name: name, symbols: symbols);
}
