// ============================================================================
// File    : coin_page_entity.dart
// Layer   : Domain / Entity
// Feature : Coins
// Purpose : One page of paginated coin results returned by the repository.
// ============================================================================

import 'package:equatable/equatable.dart';

import 'coin_entity.dart';

/// A single page of coins plus pagination / freshness metadata.
class CoinPage extends Equatable {
  const CoinPage({
    required this.coins,
    required this.total,
    required this.hasMore,
    required this.stale,
  });

  /// Coins contained in this page.
  final List<Coin> coins;

  /// Total number of coins matching the query (across all pages).
  final int total;

  /// Whether another page can be requested.
  final bool hasMore;

  /// True when the server answered from cache (live prices unavailable).
  final bool stale;

  @override
  List<Object?> get props => [coins, total, hasMore, stale];
}
