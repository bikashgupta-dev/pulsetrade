import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pulsetrade/core/network/binance_api_client.dart';
import 'package:pulsetrade/core/network/binance_ws_client.dart';
import 'package:pulsetrade/features/markets/data/datasources/binance_market_data_source.dart';
import 'package:pulsetrade/features/markets/data/datasources/markets_data_source.dart';
import 'package:pulsetrade/features/markets/data/datasources/simulated_market_data_source.dart';
import 'package:pulsetrade/features/markets/data/repositories/markets_repository_impl.dart';
import 'package:pulsetrade/features/markets/domain/repositories/markets_repository.dart';
import 'package:pulsetrade/features/markets/domain/usecases/markets_usecases.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_bloc.dart';
import 'package:pulsetrade/features/order_book/data/datasources/binance_order_book_data_source.dart';
import 'package:pulsetrade/features/order_book/data/datasources/order_book_data_source.dart';
import 'package:pulsetrade/features/order_book/data/datasources/simulated_order_book_data_source.dart';
import 'package:pulsetrade/features/order_book/data/repositories/order_book_repository_impl.dart';
import 'package:pulsetrade/features/order_book/domain/repositories/order_book_repository.dart';
import 'package:pulsetrade/features/order_book/domain/usecases/watch_order_book_usecase.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_bloc.dart';
import 'package:pulsetrade/features/watchlist/data/datasources/watchlist_local_data_source.dart';
import 'package:pulsetrade/features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'package:pulsetrade/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:pulsetrade/features/watchlist/domain/usecases/watchlist_usecases.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_bloc.dart';

/// Application-wide dependency injection container powered by [GetIt].
abstract final class ServiceLocator {
  static final GetIt sl = GetIt.instance;

  static Future<void> init({
    Box<dynamic>? watchlistBox,
    Box<dynamic>? alertsBox,
    bool useMockData = false,
  }) async {
    await sl.reset();

    final resolvedWatchlistBox = watchlistBox ??
        await Hive.openBox<dynamic>(WatchlistLocalDataSource.watchlistBoxName);
    final resolvedAlertsBox = alertsBox ??
        await Hive.openBox<dynamic>(WatchlistLocalDataSource.alertsBoxName);

    if (useMockData) {
      sl
        ..registerLazySingleton<SimulatedMarketDataSource>(
          SimulatedMarketDataSource.new,
          dispose: (ds) => ds.dispose(),
        )
        ..registerLazySingleton<MarketsDataSource>(
          () => sl<SimulatedMarketDataSource>(),
        )
        ..registerLazySingleton<OrderBookDataSource>(
          () => SimulatedOrderBookDataSource(sl<SimulatedMarketDataSource>()),
        );
    } else {
      sl
        ..registerLazySingleton<Dio>(
          () => Dio(
            BaseOptions(
              baseUrl: BinanceApiClient.defaultBaseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              headers: const {'Accept': 'application/json'},
            ),
          ),
        )
        ..registerLazySingleton<BinanceApiClient>(
          () => BinanceApiClient(dio: sl<Dio>()),
        )
        ..registerLazySingleton<BinanceWsClient>(
          BinanceWsClient.new,
          dispose: (ws) => ws.dispose(),
        )
        ..registerLazySingleton<MarketsDataSource>(
          () => BinanceMarketDataSource(
            apiClient: sl<BinanceApiClient>(),
            wsClient: sl<BinanceWsClient>(),
          ),
        )
        ..registerLazySingleton<OrderBookDataSource>(
          () => BinanceOrderBookDataSource(
            apiClient: sl<BinanceApiClient>(),
            wsClient: sl<BinanceWsClient>(),
          ),
        );
    }

    sl
      ..registerLazySingleton<WatchlistLocalDataSource>(
        () => WatchlistLocalDataSource(
          watchlistBox: resolvedWatchlistBox,
          alertsBox: resolvedAlertsBox,
        ),
      )

      // Repositories
      ..registerLazySingleton<MarketsRepository>(
        () => MarketsRepositoryImpl(sl<MarketsDataSource>()),
      )
      ..registerLazySingleton<OrderBookRepository>(
        () => OrderBookRepositoryImpl(sl<OrderBookDataSource>()),
      )
      ..registerLazySingleton<WatchlistRepository>(
        () => WatchlistRepositoryImpl(sl<WatchlistLocalDataSource>()),
      )

      // Use cases
      ..registerLazySingleton(() => GetMarketsUseCase(sl<MarketsRepository>()))
      ..registerLazySingleton(() => WatchMarketsUseCase(sl<MarketsRepository>()))
      ..registerLazySingleton(
        () => GetPriceSeriesUseCase(sl<MarketsRepository>()),
      )
      ..registerLazySingleton(
        () => WatchPriceSeriesUseCase(sl<MarketsRepository>()),
      )
      ..registerLazySingleton(
        () => WatchOrderBookUseCase(sl<OrderBookRepository>()),
      )
      ..registerLazySingleton(
        () => GetSavedPairsUseCase(sl<WatchlistRepository>()),
      )
      ..registerLazySingleton(
        () => ToggleSavedPairUseCase(sl<WatchlistRepository>()),
      )
      ..registerLazySingleton(
        () => GetAlertsUseCase(sl<WatchlistRepository>()),
      )
      ..registerLazySingleton(
        () => CreateAlertUseCase(sl<WatchlistRepository>()),
      )
      ..registerLazySingleton(
        () => ToggleAlertUseCase(sl<WatchlistRepository>()),
      )
      ..registerLazySingleton(
        () => DeleteAlertUseCase(sl<WatchlistRepository>()),
      )

      // BLoCs
      ..registerFactory<MarketsBloc>(
        () => MarketsBloc(
          watchMarkets: sl<WatchMarketsUseCase>(),
          connectionStateStream: sl.isRegistered<BinanceWsClient>()
              ? sl<BinanceWsClient>().connectionState
              : null,
        ),
      )
      ..registerFactory<OrderBookBloc>(
        () => OrderBookBloc(
          watchOrderBook: sl<WatchOrderBookUseCase>(),
          watchPriceSeries: sl<WatchPriceSeriesUseCase>(),
        ),
      )
      ..registerFactory<WatchlistBloc>(
        () => WatchlistBloc(
          getSavedPairs: sl<GetSavedPairsUseCase>(),
          toggleSavedPair: sl<ToggleSavedPairUseCase>(),
          getAlerts: sl<GetAlertsUseCase>(),
          createAlert: sl<CreateAlertUseCase>(),
          toggleAlert: sl<ToggleAlertUseCase>(),
          deleteAlert: sl<DeleteAlertUseCase>(),
        ),
      );
  }
}
