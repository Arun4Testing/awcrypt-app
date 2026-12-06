// ============================================================================
// File    : get_coins_usecase.dart
// Layer   : Domain / UseCase
// Feature : Coins
// Purpose : Single business action - "get a page of coins for a query".
//           The bloc talks to this use case, never to the repository directly.
// ============================================================================

import 'package:equatable/equatable.dart';

import '../entity/coin_page_entity.dart';
import '../entity/coins_query_entity.dart';
import '../repository/coins_repository.dart';

/// Input parameters for [GetCoinsUseCase].
class GetCoinsParams extends Equatable {
  const GetCoinsParams({
    required this.page,
    required this.limit,
    required this.query,
    this.refresh = false,
  });

  final int page;
  final int limit;
  final CoinsQuery query;

  /// True for pull-to-refresh / timer refreshes (skip the short-lived cache).
  final bool refresh;

  @override
  List<Object?> get props => [page, limit, query, refresh];
}

/// Fetches a page of coins through [CoinsRepository].
class GetCoinsUseCase {
  const GetCoinsUseCase(this._repository);

  final CoinsRepository _repository;

  Future<CoinPage> call(GetCoinsParams params) => _repository.getCoins(
        page: params.page,
        limit: params.limit,
        query: params.query,
        refresh: params.refresh,
      );
}
