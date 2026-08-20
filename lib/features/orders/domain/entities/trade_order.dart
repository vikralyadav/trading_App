import 'package:equatable/equatable.dart';

import '../../../../core/money/money.dart';
import 'order_side.dart';

/// An executed market order.
///
/// [executedPrice] is the LTP captured at the instant of submission, stored on
/// the order itself. The order book therefore stays truthful even though the
/// live price has moved on by the time the confirmation screen renders.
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
