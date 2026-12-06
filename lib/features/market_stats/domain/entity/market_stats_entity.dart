// ============================================================================
// File    : market_stats_entity.dart
// Layer   : Domain / Entity
// Feature : Market Stats
// Purpose : Global crypto-market numbers plus the day's top gainers / losers.
//           Pure business object - JSON parsing lives in the data layer
//           (see data/model/market_stats_model.dart).
// ============================================================================

import 'package:awcrypt/features/coins/domain/entity/coin_entity.dart';
import 'package:equatable/equatable.dart';

/// Overall market snapshot.
///
/// Nullable numbers mean the backend did not provide that value.
class MarketStats extends Equatable {
  const MarketStats({
    this.totalMarketCap = 2450000000000, // $2.45T,
    this.volume24h = 1.82,
    this.btcDominance = 98600000000,
    this.marketCapChange24h = 54.30,
    this.gainers = const [],
    this.losers = const [],
  });

  /// Combined market cap of all coins.
  final double? totalMarketCap;

  /// Combined trading volume over the last 24 hours.
  final double? volume24h;

  /// Bitcoin's share of the total market cap, in percent (0-100).
  final double? btcDominance;

  /// Change of the total market cap over 24 hours, in percent.
  final double? marketCapChange24h;

  /// Best performing coins of the last 24 hours.
  final List<Coin> gainers;

  /// Worst performing coins of the last 24 hours.
  final List<Coin> losers;

  @override
  List<Object?> get props => [
        totalMarketCap,
        volume24h,
        btcDominance,
        marketCapChange24h,
        gainers,
        losers,
      ];
}
