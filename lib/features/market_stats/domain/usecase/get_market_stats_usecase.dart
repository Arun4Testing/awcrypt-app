// ============================================================================
// File    : get_market_stats_usecase.dart
// Layer   : Domain / UseCase
// Feature : Market Stats
// Purpose : Business action - "get the current market statistics".
// ============================================================================

import '../entity/market_stats_entity.dart';
import '../repository/market_stats_repository.dart';

/// Loads [MarketStats] through [MarketStatsRepository].
class GetMarketStatsUseCase {
  const GetMarketStatsUseCase(this._repository);

  final MarketStatsRepository _repository;

  Future<MarketStats> call({bool refresh = false}) =>
      _repository.getStats(refresh: refresh);
}
