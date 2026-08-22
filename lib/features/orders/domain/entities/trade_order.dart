import 'package:equatable/equatable.dart';

import '../../../../core/money/money.dart';
import 'order_side.dart';


class TradeOrder extends Equatable {
  const TradeOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executedPrice,
    required this.placedAt,
    this.realisedPnl,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final Money executedPrice;
  final DateTime placedAt;

  /// Booked profit or loss. Only meaningful for a sell.
  final Money? realisedPnl;

  Money get orderValue => executedPrice * quantity;

  @override
  List<Object?> get props => <Object?>[
        id,
        symbol,
        side,
        quantity,
        executedPrice,
        placedAt,
        realisedPnl,
      ];
}
