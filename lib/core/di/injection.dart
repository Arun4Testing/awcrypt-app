import 'package:awcrypt/features/coin_details/data/datasource/coin_details_remote_datasource.dart';
import 'package:awcrypt/features/coin_details/data/repository/coin_details_repository_impl.dart';
import 'package:awcrypt/features/coin_details/domain/repository/coin_details_repository.dart';
import 'package:awcrypt/features/coin_details/domain/usecase/get_coin_chart_usecase.dart';
import 'package:awcrypt/features/coin_details/domain/usecase/get_coin_details_usecase.dart';
import 'package:awcrypt/features/coins/data/datasource/coins_remote_datasource.dart';
import 'package:awcrypt/features/coins/data/repository/coins_repository_impl.dart';
import 'package:awcrypt/features/coins/domain/repository/coins_repository.dart';
import 'package:awcrypt/features/coins/domain/usecase/get_coins_usecase.dart';
import 'package:awcrypt/features/coins/presentation/bloc/coins_bloc.dart';
import 'package:awcrypt/features/market_stats/data/datasource/market_stats_remote_datasource.dart';
import 'package:awcrypt/features/market_stats/data/repository/market_stats_repository_impl.dart';
import 'package:awcrypt/features/market_stats/domain/repository/market_stats_repository.dart';
import 'package:awcrypt/features/market_stats/domain/usecase/get_market_stats_usecase.dart';
import 'package:awcrypt/features/market_stats/presentation/bloc/market_stats_bloc.dart';
import 'package:awcrypt/features/watchlist/data/datasource/watchlist_local_datasource.dart';
import 'package:awcrypt/features/watchlist/data/repository/watchlist_repository_impl.dart';
import 'package:awcrypt/features/watchlist/domain/repository/watchlist_repository.dart';
import 'package:awcrypt/features/watchlist/domain/usecase/add_to_watchlist_usecase.dart';
import 'package:awcrypt/features/watchlist/domain/usecase/get_watchlist_ids_usecase.dart';
import 'package:awcrypt/features/watchlist/domain/usecase/get_watchlist_usecase.dart';
import 'package:awcrypt/features/watchlist/domain/usecase/remove_from_watchlist_usecase.dart';
import 'package:awcrypt/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/api_service.dart';

final sl = GetIt.instance;

Future<void> initDI() async {
  // Watchlist is stored directly in SharedPreferences.
  sl.registerSingleton<SharedPreferences>(
      await SharedPreferences.getInstance());

  // Binance public REST API
  sl.registerLazySingleton<ApiService>(() => ApiService(createDio()));

  // Watchlist storage is registered first because the coins repository uses it
  // for the "Watchlisted" filter.
  sl.registerLazySingleton<WatchlistLocalDataSource>(
      () => WatchlistLocalDataSourceImpl(sl()));

  // Coins
  sl.registerLazySingleton<CoinsRemoteDataSource>(
      () => CoinsRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<CoinsRepository>(
      () => CoinsRepositoryImpl(sl(), sl()));
  sl.registerLazySingleton(() => GetCoinsUseCase(sl()));
  sl.registerFactory(() => CoinsBloc(sl()));

  // Coin details
  sl.registerLazySingleton<CoinDetailsRemoteDataSource>(
      () => CoinDetailsRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<CoinDetailsRepository>(
      () => CoinDetailsRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetCoinDetailsUseCase(sl()));
  sl.registerLazySingleton(() => GetCoinChartUseCase(sl()));

  // Market stats (built from the same Binance tickers as the coin list)
  sl.registerLazySingleton<MarketStatsRemoteDataSource>(
      () => MarketStatsRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<MarketStatsRepository>(
      () => MarketStatsRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetMarketStatsUseCase(sl()));
  sl.registerFactory(() => MarketStatsBloc(sl()));

  // Watchlist: ids from SharedPreferences, prices from Binance.
  sl.registerLazySingleton<WatchlistRepository>(
      () => WatchlistRepositoryImpl(sl(), sl()));
  sl.registerLazySingleton(() => GetWatchlistUseCase(sl()));
  sl.registerLazySingleton(() => GetWatchlistIdsUseCase(sl()));
  sl.registerLazySingleton(() => AddToWatchlistUseCase(sl()));
  sl.registerLazySingleton(() => RemoveFromWatchlistUseCase(sl()));
  // One shared watchlist bloc = one source of truth for every star.
  sl.registerFactory(() => WatchlistBloc(sl(), sl(), sl(), sl()));
}
