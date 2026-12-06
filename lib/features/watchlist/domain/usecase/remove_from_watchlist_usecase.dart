// ============================================================================
// File    : remove_from_watchlist_usecase.dart
// Layer   : Domain / UseCase
// Feature : Watchlist
// Purpose : Business action - "remove a coin from my watchlist".
// ============================================================================

import '../repository/watchlist_repository.dart';

/// Removes a coin from the watchlist through [WatchlistRepository].
class RemoveFromWatchlistUseCase {
  const RemoveFromWatchlistUseCase(this._repository);

  final WatchlistRepository _repository;

  Future<void> call(String coinId) => _repository.remove(coinId);
}
