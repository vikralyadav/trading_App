import 'package:equatable/equatable.dart';

import '../../../../core/money/money.dart';

/// Direction of the most recent tick, used to drive the flash colour.
enum TickDirection { up, down, flat }

/// The current state of one instrument in the market.
class Quote extends Equatable {
  const Quote({
    required this.symbol,
    required this.lastTradedPrice,
    required this.previousClose,
    required this.direction,
    required this.updatedAt,
  });

  final String symbol;
  final Money lastTradedPrice;

  /// Yesterday's close. Change and change% are always measured against this,
  /// which is why they survive an app restart.
  final Money previousClose;

  final TickDirection direction;
  final DateTime updatedAt;

  Money get change => lastTradedPrice - previousClose;

  double get changePercent => change.percentOf(previousClose);

  bool get isUp => change.isPositive;
  bool get isDown => change.isNegative;

  Quote copyWith({
    Money? lastTradedPrice,
    Money? previousClose,
    TickDirection? direction,
    DateTime? updatedAt,
  }) {
    return Quote(
      symbol: symbol,
      lastTradedPrice: lastTradedPrice ?? this.lastTradedPrice,
      previousClose: previousClose ?? this.previousClose,
      direction: direction ?? this.direction,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props =>
      <Object?>[symbol, lastTradedPrice, previousClose, direction, updatedAt];
}
