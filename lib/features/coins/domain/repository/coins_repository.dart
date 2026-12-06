// ============================================================================
// File    : coins_repository.dart
// Layer   : Domain / Repository (contract)
// Feature : Coins
// Purpose : Abstract contract the domain layer depends on. The concrete
//           implementation lives in data/repository/coins_repository_impl.dart.
// ============================================================================

import '../entity/coin_page_entity.dart';
import '../entity/coins_query_entity.dart';

/// Contract for fetching coin data.
abstract class CoinsRepository {
  /// Fetches one page of coins matching [query]. [refresh] asks for fresh prices
  /// instead of a recently cached copy.
  ///
  /// Throws a `Failure` when the request or parsing fails.
  Future<CoinPage> getCoins({
    required int page,
    required int limit,
    required CoinsQuery query,
    bool refresh = false,
  });
}
