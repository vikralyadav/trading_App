import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/trade_order.dart';
import '../../domain/repositories/order_repository.dart';

class OrderHistoryState extends Equatable {
  const OrderHistoryState({this.orders = const <TradeOrder>[]});

  final List<TradeOrder> orders;

  bool get isEmpty => orders.isEmpty;

  @override
  List<Object?> get props => <Object?>[orders];
}

/// Read-only projection of the order book. Orders are appended by
/// [PlaceOrder] through the repository, never by this cubit.
class OrderHistoryCubit extends Cubit<OrderHistoryState> {
  OrderHistoryCubit(this._repository) : super(const OrderHistoryState()) {
    emit(OrderHistoryState(orders: _repository.current));
    _subscription = _repository.changes.listen(
      (List<TradeOrder> orders) => emit(OrderHistoryState(orders: orders)),
    );
  }

  final OrderRepository _repository;
  StreamSubscription<List<TradeOrder>>? _subscription;

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
