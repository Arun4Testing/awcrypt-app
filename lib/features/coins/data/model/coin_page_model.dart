// ============================================================================
// File    : coin_page_model.dart
// Layer   : Data / Model
// Feature : Coins
// Purpose : JSON-aware version of the [CoinPage] entity. Binance returns every
//           market at once, so a page is cut from the already filtered and
//           sorted list.
// ============================================================================

import '../../domain/entity/coin_entity.dart';
import '../../domain/entity/coin_page_entity.dart';

/// Data-layer representation of a [CoinPage].
class CoinPageModel extends CoinPage {
  const CoinPageModel({
    required super.coins,
    required super.total,
    required super.hasMore,
    required super.stale,
  });

  /// Cuts page [page] (1-based) of size [limit] out of [all].
  factory CoinPageModel.fromList(List<Coin> all,
      {required int page, required int limit}) {
    final start = (page - 1) * limit;
    final end = start + limit;
    final slice = start >= all.length
        ? <Coin>[]
        : all.sublist(start, end > all.length ? all.length : end);
    return CoinPageModel(
      coins: slice,
      total: all.length,
      hasMore: end < all.length,
      stale: false,
    );
  }
}
