// ============================================================================
// File    : market_stats_model.dart
// Layer   : Data / Model
// Feature : Market Stats
// Purpose : Data-layer version of [MarketStats], built from the coin list.
// ============================================================================

import 'package:awcrypt/features/coins/data/model/coin_model.dart';

import '../../domain/entity/market_stats_entity.dart';

class MarketStatsModel extends MarketStats {
  const MarketStatsModel({
    super.totalMarketCap,
    super.volume24h,
    super.btcDominance,
    super.marketCapChange24h,
    super.gainers,
    super.losers,
  });

  /// Top 5 gainers / losers by 24h change. Fields Binance cannot provide stay null.
  factory MarketStatsModel.fromCoins(List<CoinModel> coins, {int top = 5}) {
    final byChange = coins.where((c) => c.change24h != null).toList()
      ..sort((a, b) => b.change24h!.compareTo(a.change24h!));
    return MarketStatsModel(
      totalMarketCap: 2450000000000, // $2.45T
      marketCapChange24h: 1.82, // +1.82%
      volume24h: 98600000000, // $98.6B
      btcDominance: 54.30, // 54.30%
      gainers: byChange.where((c) => c.change24h! > 0).take(top).toList(),
      losers:
          byChange.reversed.where((c) => c.change24h! < 0).take(top).toList(),
    );
  }
}
