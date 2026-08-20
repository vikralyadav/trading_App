import '../../../../core/storage/key_value_store.dart';
import '../models/trade_order_model.dart';

abstract class OrderLocalDataSource {
  Future<List<TradeOrderModel>> read();

  Future<void> write(List<TradeOrderModel> orders);

  Future<void> clear();
}

class OrderLocalDataSourceImpl implements OrderLocalDataSource {
  OrderLocalDataSourceImpl(this._store);

  final KeyValueStore _store;

  @override
  Future<List<TradeOrderModel>> read() async {
    final Map<String, dynamic>? json = await _store.readJson(StorageKeys.orders);
    if (json == null) return const <TradeOrderModel>[];
    final List<dynamic> items = json['items'] as List<dynamic>? ?? <dynamic>[];
    return items
        .whereType<Map<String, dynamic>>()
        .map(TradeOrderModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<void> write(List<TradeOrderModel> orders) {
    return _store.writeJson(StorageKeys.orders, <String, dynamic>{
      'items': orders.map((TradeOrderModel o) => o.toJson()).toList(),
    });
  }

  @override
  Future<void> clear() => _store.remove(StorageKeys.orders);
}
