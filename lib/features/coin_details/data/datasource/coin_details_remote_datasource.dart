// ============================================================================
// File    : coin_details_remote_datasource.dart
// Layer   : Data / Datasource
// Feature : Coin Details
// Purpose : Reads one coin (`/api/v3/ticker/24hr?symbol=`) and its price chart
//           (`/api/v3/klines`) from Binance.
// ============================================================================

import 'package:awcrypt/features/coins/data/model/coin_model.dart';

import '../../../../core/network/api_service.dart';
import '../../domain/entity/chart_range_entity.dart';
import '../model/chart_point_model.dart';

abstract class CoinDetailsRemoteDataSource {
  /// 24h statistics of one market, e.g. `BTCUSDT`.
  Future<CoinModel> getCoin(String id);

  /// Price history for [range].
  Future<List<ChartPointModel>> getChart(String id, ChartRange range);
}

class CoinDetailsRemoteDataSourceImpl implements CoinDetailsRemoteDataSource {
  CoinDetailsRemoteDataSourceImpl(this._api);

  final ApiService _api;

  @override
  Future<CoinModel> getCoin(String id) async {
    final json = await _api.get('/api/v3/ticker/24hr', query: {'symbol': id});
    return guardParse(
      () => CoinModel.fromTicker(Map<String, dynamic>.from(json as Map)),
    );
  }

  @override
  Future<List<ChartPointModel>> getChart(String id, ChartRange range) async {
    final json = await _api.get('/api/v3/klines', query: {
      'symbol': id,
      'interval': range.interval,
      'limit': range.limit,
    });
    return guardParse(() => ChartPointModel.listFromJson(json));
  }
}
