// ============================================================================
// File    : coins_repository_impl.dart
// Layer   : Data / Repository (implementation)
// Feature : Coins
// Purpose : Implements the domain [CoinsRepository] contract. Gets every market
//           from the remote datasource, applies search / sort / filter and cuts
//           the requested page.
// ============================================================================

import '../../../watchlist/data/datasource/watchlist_local_datasource.dart';
import '../../domain/entity/coin_page_entity.dart';
import '../../domain/entity/coins_query_entity.dart';
import '../../domain/repository/coins_repository.dart';
import '../datasource/coins_remote_datasource.dart';
import '../model/coin_page_model.dart';

/// Default [CoinsRepository] implementation.
class CoinsRepositoryImpl implements CoinsRepository {
  const CoinsRepositoryImpl(this._remote, this._watchlist);

  final CoinsRemoteDataSource _remote;

  /// Needed for the "Watchlisted" filter.
  final WatchlistLocalDataSource _watchlist;

  @override
  Future<CoinPage> getCoins({
    required int page,
    required int limit,
    required CoinsQuery query,
    bool refresh = false,
  }) async {
    final all = await _remote.getAll(refresh: refresh);
    final watched = query.filter == 'watchlisted'
        ? (await _watchlist.getIds()).toSet()
        : <String>{};
    return CoinPageModel.fromList(query.apply(all, watched),
        page: page, limit: limit);
  }
}
