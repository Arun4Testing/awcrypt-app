// ============================================================================
// File    : market_stats_repository.dart
// Layer   : Domain / Repository (contract)
// Feature : Market Stats
// Purpose : Abstract contract for loading market statistics. Implemented in
//           data/repository/market_stats_repository_impl.dart.
// ============================================================================

import '../entity/market_stats_entity.dart';

/// Contract for market statistics data.
abstract class MarketStatsRepository {
  /// Loads the current market statistics.
  ///
  /// Throws a `Failure` when the request or parsing fails.
  Future<MarketStats> getStats({bool refresh = false});
}
