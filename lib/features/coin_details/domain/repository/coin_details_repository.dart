// ============================================================================
// File    : coin_details_repository.dart
// Layer   : Domain / Repository (contract)
// Feature : Coin Details
// Purpose : Abstract contract for loading a single coin and its price chart.
//           Implemented in data/repository/coin_details_repository_impl.dart.
// ============================================================================

import 'package:awcrypt/features/coins/domain/entity/coin_entity.dart';

import '../entity/chart_point_entity.dart';
import '../entity/chart_range_entity.dart';

/// Contract for coin detail data.
abstract class CoinDetailsRepository {
  /// Loads the full details of the coin with [id].
  ///
  /// Throws a `Failure` when the request or parsing fails.
  Future<Coin> getCoin(String id);

  /// Loads the price history of coin [id] for the given [range].
  ///
  /// Throws a `Failure` when the request or parsing fails.
  Future<List<ChartPoint>> getChart(String id, ChartRange range);
}
