import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/market/domain/repositories/market_repository.dart';
import '../features/market/presentation/cubit/feed_settings_cubit.dart';
import '../features/orders/domain/repositories/order_repository.dart';
import '../features/orders/presentation/bloc/order_history_cubit.dart';
import '../features/portfolio/domain/repositories/portfolio_repository.dart';
import '../features/portfolio/presentation/bloc/holdings_bloc.dart';
import '../features/watchlist/domain/usecases/watchlist_usecases.dart';
import '../features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'di/injector.dart';
import 'home_page.dart';
import 'theme/app_theme.dart';

/// Root widget.
///
/// Repositories are provided above the blocs so any widget can reach the market
/// book for a per-symbol subscription, while application state stays in blocs.
class TradingApp extends StatefulWidget {
  const TradingApp({super.key});

  @override
  State<TradingApp> createState() => _TradingAppState();
}

class _TradingAppState extends State<TradingApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Stop burning cycles on a market nobody is watching, and flush the book so
  /// the next cold start opens on the last known prices.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final MarketRepository market = sl<MarketRepository>();
    switch (state) {
      case AppLifecycleState.resumed:
        market.resume();
      case AppLifecycleState.inactive:
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        market.pause();
        unawaited(market.persistSnapshot());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: <RepositoryProvider<dynamic>>[
        RepositoryProvider<MarketRepository>.value(value: sl<MarketRepository>()),
        RepositoryProvider<PortfolioRepository>.value(
          value: sl<PortfolioRepository>(),
        ),
        RepositoryProvider<OrderRepository>.value(value: sl<OrderRepository>()),
      ],
      child: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<WatchlistBloc>(
            create: (BuildContext context) => WatchlistBloc(
              loadWatchlists: sl<LoadWatchlists>(),
              createWatchlist: sl<CreateWatchlist>(),
              renameWatchlist: sl<RenameWatchlist>(),
              deleteWatchlist: sl<DeleteWatchlist>(),
              selectWatchlist: sl<SelectWatchlist>(),
              addSymbol: sl<AddSymbolToWatchlist>(),
              removeSymbol: sl<RemoveSymbolFromWatchlist>(),
              reorderSymbols: sl<ReorderWatchlistSymbols>(),
            )..add(const WatchlistStarted()),
          ),
          BlocProvider<HoldingsBloc>(
            create: (BuildContext context) => HoldingsBloc(
              portfolioRepository: sl<PortfolioRepository>(),
              marketRepository: sl<MarketRepository>(),
            )..add(const HoldingsStarted()),
          ),
          BlocProvider<OrderHistoryCubit>(
            create: (BuildContext context) =>
                OrderHistoryCubit(sl<OrderRepository>()),
          ),
          BlocProvider<FeedSettingsCubit>(
            create: (BuildContext context) =>
                FeedSettingsCubit(sl<MarketRepository>()),
          ),
        ],
        child: MaterialApp(
          title: 'Trading Terminal',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark(),
          home: const HomePage(),
        ),
      ),
    );
  }
}
