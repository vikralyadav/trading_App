import '../../../../core/money/money.dart';
import '../../domain/entities/order_side.dart';
import '../../domain/entities/trade_order.dart';

class TradeOrderModel {
  const TradeOrderModel({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.pricePaise,
    required this.placedAtMillis,
    this.realisedPnlPaise,
  });

  factory TradeOrderModel.fromEntity(TradeOrder order) => TradeOrderModel(
        id: order.id,
        symbol: order.symbol,
        side: order.side.name,
        quantity: order.quantity,
        pricePaise: order.executedPrice.paise,
        placedAtMillis: order.placedAt.millisecondsSinceEpoch,
        realisedPnlPaise: order.realisedPnl?.paise,
      );

  factory TradeOrderModel.fromJson(Map<String, dynamic> json) =>
      TradeOrderModel(
        id: json['id'] as String,
        symbol: json['symbol'] as String,
        side: json['side'] as String,
        quantity: json['qty'] as int,
        pricePaise: json['price'] as int,
        placedAtMillis: json['at'] as int,
        realisedPnlPaise: json['pnl'] as int?,
      );

  final String id;
  final String symbol;
  final String side;
  final int quantity;
  final int pricePaise;
  final int placedAtMillis;
  final int? realisedPnlPaise;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'symbol': symbol,
        'side': side,
        'qty': quantity,
        'price': pricePaise,
        'at': placedAtMillis,
        'pnl': realisedPnlPaise,
      };

  TradeOrder toEntity() => TradeOrder(
        id: id,
        symbol: symbol,
        side: OrderSide.fromName(side),
        quantity: quantity,
        executedPrice: Money(pricePaise),
        placedAt: DateTime.fromMillisecondsSinceEpoch(placedAtMillis),
        realisedPnl:
            realisedPnlPaise == null ? null : Money(realisedPnlPaise!),
      );
}
