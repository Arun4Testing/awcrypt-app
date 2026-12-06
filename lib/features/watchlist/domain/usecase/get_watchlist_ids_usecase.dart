// ============================================================================
// File    : get_watchlist_ids_usecase.dart
// Layer   : Domain / UseCase
// Feature : Watchlist
// Purpose : Reads just the watched ids (instant, no network), so the stars are
//           correct even when prices cannot be loaded.
// ============================================================================

import '../repository/watchlist_repository.dart';

class GetWatchlistIdsUseCase {
  const GetWatchlistIdsUseCase(this._repository);

  final WatchlistRepository _repository;

  Future<List<String>> call() => _repository.getIds();
}
