// ============================================================================
// File    : watchlist_repository_impl.dart
// Layer   : Data / Repository (implementation)
// Feature : Watchlist
// Purpose : The watched ids come from SharedPreferences; their prices come from
//           the same Binance datasource the coin list uses.
// ============================================================================

import '../../../coins/data/datasource/coins_remote_datasource.dart';
import '../../../coins/domain/entity/coin_entity.dart';
import '../../domain/repository/watchlist_repository.dart';
import '../datasource/watchlist_local_datasource.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  const WatchlistRepositoryImpl(this._local, this._coins);

  final WatchlistLocalDataSource _local;
  final CoinsRemoteDataSource _coins;

  @override
  Future<List<String>> getIds() => _local.getIds();

  @override
  Future<List<Coin>> getWatchlist() async {
    final ids = await _local.getIds();
    if (ids.isEmpty) return const [];
    final all = await _coins.getAll(refresh: true);
    final byId = {for (final c in all) c.id: c};
    return [
      for (final id in ids)
        if (byId[id] case final c?) c.copyWith(isWatchlisted: true),
    ];
  }

  @override
  Future<void> add(String coinId) => _local.add(coinId);

  @override
  Future<void> remove(String coinId) => _local.remove(coinId);
}
