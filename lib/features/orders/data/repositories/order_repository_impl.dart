import 'dart:async';

import '../../domain/entities/trade_order.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_local_data_source.dart';
import '../models/trade_order_model.dart';

class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl(this._local);

  /// Newest first — the order book is always read most-recent-first.
  static const int _maxStoredOrders = 500;

  final OrderLocalDataSource _local;
  final StreamController<List<TradeOrder>> _controller =
      StreamController<List<TradeOrder>>.broadcast();

  List<TradeOrder> _orders = const <TradeOrder>[];

  @override
  List<TradeOrder> get current => _orders;

  @override
  Stream<List<TradeOrder>> get changes => _controller.stream;

  @override
  Future<List<TradeOrder>> load() async {
    final List<TradeOrderModel> models = await _local.read();
    _orders = models
        .map((TradeOrderModel m) => m.toEntity())
        .toList(growable: false);
    _emit();
    return _orders;
  }

  @override
  Future<void> record(TradeOrder order) async {
    final List<TradeOrder> next = <TradeOrder>[order, ..._orders];
    _orders = next.length > _maxStoredOrders
        ? next.sublist(0, _maxStoredOrders)
        : next;
    await _local.write(
      _orders.map(TradeOrderModel.fromEntity).toList(growable: false),
    );
    _emit();
  }

  @override
  Future<void> clear() async {
    _orders = const <TradeOrder>[];
    await _local.clear();
    _emit();
  }

  void _emit() {
    if (!_controller.isClosed) _controller.add(_orders);
  }

  @override
  Future<void> dispose() => _controller.close();
}
