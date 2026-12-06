// ============================================================================
// File    : coins_remote_datasource.dart
// Layer   : Data / Datasource
// Feature : Coins
// Purpose : Talks to Binance (`/api/v3/ticker/24hr`) through [ApiService] and
//           converts the raw response into data models.
//
//           One request returns every market, so the result is cached for a
//           short time and concurrent requests share one network call.
// ============================================================================

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/api_service.dart';
import '../model/coin_model.dart';

/// Contract for the remote source of coin data.
abstract class CoinsRemoteDataSource {
  /// Every tradable USDT market. [refresh] true accepts only very fresh data
  /// (pull-to-refresh / timers); false allows a copy up to a minute old.
  Future<List<CoinModel>> getAll({bool refresh = false});
}

/// [CoinsRemoteDataSource] backed by Binance's public REST API.
class CoinsRemoteDataSourceImpl implements CoinsRemoteDataSource {
  CoinsRemoteDataSourceImpl(this._api);

  final ApiService _api;

  List<CoinModel>? _cache;
  DateTime? _fetchedAt;
  Future<List<CoinModel>>? _inflight;

  @override
  Future<List<CoinModel>> getAll({bool refresh = false}) {
    final cache = _cache;
    final at = _fetchedAt;
    final maxAge =
        refresh ? AppConstants.tickerMinGap : AppConstants.tickerCacheTtl;
    if (cache != null && at != null && DateTime.now().difference(at) < maxAge) {
      return Future.value(cache);
    }
    return _inflight ??= _fetch().whenComplete(() => _inflight = null);
  }

  Future<List<CoinModel>> _fetch() async {
    final json = await _api.get('/api/v3/ticker/24hr');
    // guardParse converts any parsing exception into a Failure.
    final coins = guardParse(() => CoinModel.listFromTickers(json));
    if (coins.isEmpty) {
      throw const UnknownFailure('Binance returned no market data.');
    }
    _cache = coins;
    _fetchedAt = DateTime.now();
    return coins;
  }
}
