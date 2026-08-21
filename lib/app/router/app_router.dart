import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/market/domain/repositories/market_repository.dart';
import '../../features/market/presentation/pages/feed_settings_page.dart';
import '../../features/orders/domain/entities/order_side.dart';
import '../../features/orders/domain/entities/trade_order.dart';
import '../../features/orders/domain/usecases/place_order.dart';
import '../../features/orders/presentation/bloc/ticket_bloc.dart';
import '../../features/orders/presentation/pages/order_confirmation_page.dart';
import '../../features/orders/presentation/pages/order_history_page.dart';
import '../../features/orders/presentation/pages/ticket_page.dart';
import '../../features/portfolio/domain/repositories/portfolio_repository.dart';
import '../di/injector.dart';

/// Routes are built as objects rather than registered by name so that each
/// screen's dependencies are visible at the call site.
class AppRouter {
  const AppRouter._();

  /// Opens the ticket, pre-filled for [symbol]. Every entry point into the
  /// ticket — a watchlist row, a holdings row, the market list — comes through
  /// here, so pre-filling can never be forgotten.
  static Route<void> ticket({
    required String symbol,
    OrderSide side = OrderSide.buy,
  }) {
    return MaterialPageRoute<void>(
      builder: (BuildContext context) => BlocProvider<TicketBloc>(
        create: (BuildContext context) => TicketBloc(
          marketRepository: sl<MarketRepository>(),
          portfolioRepository: sl<PortfolioRepository>(),
          placeOrder: sl<PlaceOrder>(),
          symbol: symbol,
          side: side,
        )..add(TicketStarted(symbol: symbol, side: side)),
        child: const TicketPage(),
      ),
    );
  }

  static Route<void> confirmation(TradeOrder order) {
    return MaterialPageRoute<void>(
      builder: (BuildContext context) => OrderConfirmationPage(order: order),
    );
  }

  static Route<void> orderHistory() {
    return MaterialPageRoute<void>(
      builder: (BuildContext context) => const OrderHistoryPage(),
    );
  }

  static Route<void> feedSettings() {
    return MaterialPageRoute<void>(
      builder: (BuildContext context) => const FeedSettingsPage(),
    );
  }
}
