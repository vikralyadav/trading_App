import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/key_value_store.dart';
import '../../features/market/data/datasources/market_local_data_source.dart';
import '../../features/market/data/datasources/mock_market_feed.dart';
import '../../features/market/data/repositories/market_repository_impl.dart';
import '../../features/market/domain/repositories/market_repository.dart';
import '../../features/orders/data/datasources/order_local_data_source.dart';
import '../../features/orders/data/repositories/order_repository_impl.dart';
import '../../features/orders/domain/repositories/order_repository.dart';
import '../../features/orders/domain/usecases/order_validator.dart';
import '../../features/orders/domain/usecases/place_order.dart';
import '../../features/portfolio/data/datasources/portfolio_local_data_source.dart';
import '../../features/portfolio/data/repositories/portfolio_repository_impl.dart';
import '../../features/portfolio/domain/repositories/portfolio_repository.dart';
import '../../features/watchlist/data/datasources/watchlist_local_data_source.dart';
import '../../features/watchlist/data/repositories/watchlist_repository_impl.dart';
import '../../features/watchlist/domain/repositories/watchlist_repository.dart';
import '../../features/watchlist/domain/usecases/watchlist_usecases.dart';

/// Service locator. The composition root wires concrete implementations to
/// abstract types here and nowhere else — no other file in the app imports a
/// `*_impl.dart`.
final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  // ---- Infrastructure ---------------------------------------------------
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<KeyValueStore>(
    () => SharedPreferencesStore(preferences),
  );

  // ---- Data sources -----------------------------------------------------
  sl.registerLazySingleton<MarketLocalDataSource>(
    () => MarketLocalDataSourceImpl(sl<KeyValueStore>()),
  );
  sl.registerLazySingleton<WatchlistLocalDataSource>(
    () => WatchlistLocalDataSourceImpl(sl<KeyValueStore>()),
  );
  sl.registerLazySingleton<PortfolioLocalDataSource>(
    () => PortfolioLocalDataSourceImpl(sl<KeyValueStore>()),
  );
  sl.registerLazySingleton<OrderLocalDataSource>(
    () => OrderLocalDataSourceImpl(sl<KeyValueStore>()),
  );

  // ---- Repositories -----------------------------------------------------
  sl.registerLazySingleton<MarketRepository>(
    () => MarketRepositoryImpl(
      feed: MockMarketFeed(),
      localDataSource: sl<MarketLocalDataSource>(),
    ),
  );
  sl.registerLazySingleton<WatchlistRepository>(
    () => WatchlistRepositoryImpl(sl<WatchlistLocalDataSource>()),
  );
  sl.registerLazySingleton<PortfolioRepository>(
    () => PortfolioRepositoryImpl(sl<PortfolioLocalDataSource>()),
  );
  sl.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(sl<OrderLocalDataSource>()),
  );

  // ---- Use cases --------------------------------------------------------
  sl.registerLazySingleton<OrderValidator>(() => const OrderValidator());
  sl.registerLazySingleton<PlaceOrder>(
    () => PlaceOrder(
      marketRepository: sl<MarketRepository>(),
      portfolioRepository: sl<PortfolioRepository>(),
      orderRepository: sl<OrderRepository>(),
      validator: sl<OrderValidator>(),
    ),
  );

  sl.registerLazySingleton<LoadWatchlists>(
    () => LoadWatchlists(sl<WatchlistRepository>()),
  );
  sl.registerLazySingleton<CreateWatchlist>(
    () => CreateWatchlist(sl<WatchlistRepository>()),
  );
  sl.registerLazySingleton<RenameWatchlist>(
    () => RenameWatchlist(sl<WatchlistRepository>()),
  );
  sl.registerLazySingleton<DeleteWatchlist>(
    () => DeleteWatchlist(sl<WatchlistRepository>()),
  );
  sl.registerLazySingleton<SelectWatchlist>(
    () => SelectWatchlist(sl<WatchlistRepository>()),
  );
  sl.registerLazySingleton<AddSymbolToWatchlist>(
    () => AddSymbolToWatchlist(sl<WatchlistRepository>()),
  );
  sl.registerLazySingleton<RemoveSymbolFromWatchlist>(
    () => RemoveSymbolFromWatchlist(sl<WatchlistRepository>()),
  );
  sl.registerLazySingleton<ReorderWatchlistSymbols>(
    () => ReorderWatchlistSymbols(sl<WatchlistRepository>()),
  );
}

/// Warms the offline caches and starts the feed before the first frame, so the
/// app opens on real numbers rather than on spinners.
Future<void> bootstrapRepositories() async {
  await Future.wait<void>(<Future<void>>[
    sl<PortfolioRepository>().load(),
    sl<OrderRepository>().load(),
  ]);
  await sl<MarketRepository>().initialise();
}
