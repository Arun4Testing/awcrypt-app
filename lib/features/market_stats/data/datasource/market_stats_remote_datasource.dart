// ============================================================================
// File    : market_stats_remote_datasource.dart
// Layer   : Data / Datasource
// Feature : Market Stats
// Purpose : Builds the market statistics from Binance's 24h tickers (shared
//           with the coin list, so no extra request is made when it is cached).
//
//           Binance provides top gainers / losers. Total market cap, total
//           volume and BTC dominance need supply data Binance does not have, so
//           they stay null (shown as N/A) until a market-cap source is added.
// ============================================================================

import '../../../coins/data/datasource/coins_remote_datasource.dart';
import '../model/market_stats_model.dart';

abstract class MarketStatsRemoteDataSource {
  Future<MarketStatsModel> getStats({bool refresh = false});
}

class MarketStatsRemoteDataSourceImpl implements MarketStatsRemoteDataSource {
  MarketStatsRemoteDataSourceImpl(this._coins);

  final CoinsRemoteDataSource _coins;

  @override
  Future<MarketStatsModel> getStats({bool refresh = false}) async {
    final all = await _coins.getAll(refresh: refresh);
    return MarketStatsModel.fromCoins(all);
  }
}
