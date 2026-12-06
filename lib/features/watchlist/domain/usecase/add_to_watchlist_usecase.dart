// ============================================================================
// File    : add_to_watchlist_usecase.dart
// Layer   : Domain / UseCase
// Feature : Watchlist
// Purpose : Business action - "add a coin to my watchlist".
// ============================================================================

import '../repository/watchlist_repository.dart';

/// Adds a coin to the watchlist through [WatchlistRepository].
class AddToWatchlistUseCase {
  const AddToWatchlistUseCase(this._repository);

  final WatchlistRepository _repository;

  Future<void> call(String coinId) => _repository.add(coinId);
}
