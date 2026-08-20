import '../entities/trade_order.dart';

abstract class OrderRepository {
  List<TradeOrder> get current;

  Stream<List<TradeOrder>> get changes;

  Future<List<TradeOrder>> load();

  Future<void> record(TradeOrder order);

  Future<void> clear();

  Future<void> dispose();
}
