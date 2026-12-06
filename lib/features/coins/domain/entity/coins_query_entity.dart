// ============================================================================
// File    : coins_query_entity.dart
// Layer   : Domain / Entity
// Feature : Coins
// Purpose : Describes how the coin list should be searched, sorted and
//           filtered. Shared by the bloc, use case and repository.
// ============================================================================

import 'package:equatable/equatable.dart';

import 'coin_entity.dart';

/// Search / sort / filter options applied to the coin list.
class CoinsQuery extends Equatable {
  const CoinsQuery({
    this.search = '',
    this.sort = 'name',
    this.order = 'asc',
    this.filter = 'all',
  });

  /// Free-text search (name or symbol).
  final String search;

  /// One of: price, market_cap, volume, change_24h, name.
  /// (`market_cap` sorts by [Coin.marketCap]; Binance does not provide it yet, so
  /// it is not offered in the UI.)
  final String sort;

  /// One of: asc, desc.
  final String order;

  /// One of: all, gainers, losers, watchlisted.
  final String filter;

  CoinsQuery copyWith({
    String? search,
    String? sort,
    String? order,
    String? filter,
  }) =>
      CoinsQuery(
        search: search ?? this.search,
        sort: sort ?? this.sort,
        order: order ?? this.order,
        filter: filter ?? this.filter,
      );

  /// Applies search, filter and sort to [coins]. [watchlist] holds the ids used
  /// by the `watchlisted` filter.
  List<Coin> apply(List<Coin> coins, Set<String> watchlist) {
    final q = search.trim().toLowerCase();
    final list = coins.where((c) {
      if (q.isNotEmpty &&
          !c.symbol.toLowerCase().contains(q) &&
          !c.name.toLowerCase().contains(q)) {
        return false;
      }
      return switch (filter) {
        'gainers' => (c.change24h ?? 0) > 0,
        'losers' => (c.change24h ?? 0) < 0,
        'watchlisted' => watchlist.contains(c.id),
        _ => true,
      };
    }).toList();

    int cmp(Coin a, Coin b) => switch (sort) {
          'price' => (a.price ?? 0).compareTo(b.price ?? 0),
          'market_cap' => (a.marketCap ?? 0).compareTo(b.marketCap ?? 0),
          'volume' => (a.volume24h ?? 0).compareTo(b.volume24h ?? 0),
          'change_24h' => (a.change24h ?? 0).compareTo(b.change24h ?? 0),
          _ => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        };
    list.sort((a, b) => order == 'asc' ? cmp(a, b) : cmp(b, a));
    return list;
  }

  /// True when no search / sort / filter has been changed from the defaults.
  bool get isDefault => this == const CoinsQuery();

  @override
  List<Object?> get props => [search, sort, order, filter];
}
