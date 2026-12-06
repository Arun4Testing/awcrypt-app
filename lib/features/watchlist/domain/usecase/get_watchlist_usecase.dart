// ============================================================================
// File    : get_watchlist_usecase.dart
// Layer   : Domain / UseCase
// Feature : Watchlist
// Purpose : Business action - "get all coins on my watchlist".
// ============================================================================

import 'package:awcrypt/features/coins/domain/entity/coin_entity.dart';

import '../repository/watchlist_repository.dart';

/// Loads the watchlist through [WatchlistRepository].
class GetWatchlistUseCase {
  const GetWatchlistUseCase(this._repository);

  final WatchlistRepository _repository;

  Future<List<Coin>> call() => _repository.getWatchlist();
}
