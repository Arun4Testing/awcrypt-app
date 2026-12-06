// ============================================================================
// File    : market_stats_repository_impl.dart
// Layer   : Data / Repository (implementation)
// Feature : Market Stats
// Purpose : Implements the domain [MarketStatsRepository] contract by
//           delegating to the remote datasource.
// ============================================================================

import '../../domain/entity/market_stats_entity.dart';
import '../../domain/repository/market_stats_repository.dart';
import '../datasource/market_stats_remote_datasource.dart';

/// Default [MarketStatsRepository] implementation.
class MarketStatsRepositoryImpl implements MarketStatsRepository {
  const MarketStatsRepositoryImpl(this._remote);

  final MarketStatsRemoteDataSource _remote;

  @override
  Future<MarketStats> getStats({bool refresh = false}) =>
      _remote.getStats(refresh: refresh);
}
