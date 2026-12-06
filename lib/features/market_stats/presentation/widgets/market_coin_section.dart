import 'package:awcrypt/features/coins/domain/entity/coin_entity.dart';
import 'package:awcrypt/features/coins/presentation/pages/coin_tile.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/state_widgets.dart';

class MarketCoinSection extends StatelessWidget {
  const MarketCoinSection({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.coins,
  });

  final String title;
  final IconData icon;
  final Color color;
  final List<Coin> coins;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 8),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color.withAlpha(32),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: cs.onSurface, width: 1.2),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
        if (coins.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'No data available.',
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          )
        else
          for (final coin in coins)
            CoinTile(
              key: ValueKey('${title}_${coin.id}'),
              coin: coin,
            ),
      ],
    );
  }
}

class MarketSkeleton extends StatelessWidget {
  const MarketSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerScope(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          children: [
            ShimmerBox(height: 150, radius: 24),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: ShimmerBox(height: 96, radius: 20)),
                SizedBox(width: 12),
                Expanded(child: ShimmerBox(height: 96, radius: 20)),
              ],
            ),
            SizedBox(height: 22),
            Align(
              alignment: Alignment.centerLeft,
              child: ShimmerBox(width: 140, height: 18),
            ),
          ],
        ),
      ),
    );
  }
}
