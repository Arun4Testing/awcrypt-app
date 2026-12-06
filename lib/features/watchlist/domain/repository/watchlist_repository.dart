// ============================================================================
// File    : watchlist_repository.dart
// Layer   : Domain / Repository (contract)
// Feature : Watchlist
// Purpose : Abstract contract for the watchlist.
// ============================================================================

import '../../../coins/domain/entity/coin_entity.dart';

abstract class WatchlistRepository {
  /// Ids of the watched coins (read from local storage, works offline).
  Future<List<String>> getIds();

  /// The watched coins with their latest prices.
  Future<List<Coin>> getWatchlist();

  Future<void> add(String coinId);

  Future<void> remove(String coinId);
}
