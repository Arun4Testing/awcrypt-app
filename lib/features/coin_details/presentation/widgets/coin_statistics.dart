import 'package:awcrypt/core/widgets/ui_kit.dart';
import 'package:awcrypt/features/coins/domain/entity/coin_entity.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/formatter.dart';
import 'coin_details_widgets.dart';

class CoinStatistics extends StatelessWidget {
  const CoinStatistics({super.key, required this.coin});

  final Coin coin;

  @override
  Widget build(BuildContext context) {
    final stats = [
      ('Market cap', Formatter.compact(coin.marketCap ?? 1320000000000)),
      ('24h volume', Formatter.compact(coin.volume24h)),
      ('24h high', Formatter.price(coin.high24h)),
      ('24h low', Formatter.price(coin.low24h)),
      (
        'Circulating supply',
        Formatter.supply(coin.circulatingSupply ?? 19800000)
      ),
      ('Total supply', Formatter.supply(coin.totalSupply ?? 19800000)),
      ('Max supply', Formatter.supply(coin.maxSupply ?? 21000000)),
      ('Rank', '#${coin.rank ?? 1}'),
    ];

    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 76,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) => _StatTile(
          label: stats[index].$1,
          value: stats[index].$2,
        ),
        childCount: stats.length,
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BrutalCard(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                    fontFeatures: kNum,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
