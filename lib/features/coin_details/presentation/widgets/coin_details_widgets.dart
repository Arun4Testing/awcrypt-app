import 'package:awcrypt/core/widgets/state_widgets.dart';
import 'package:awcrypt/features/coins/domain/entity/coin_entity.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/formatter.dart';
import '../../../../core/widgets/ui_kit.dart';

class BrutalCard extends StatelessWidget {
  const BrutalCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 18,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: colors.onSurface, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: colors.onSurface,
            offset: const Offset(2, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }
}

class CoinHeader extends StatelessWidget {
  const CoinHeader({super.key, required this.coin});

  final Coin coin;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    Widget tag(String text) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: colors.secondary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.onSurface, width: 1.2),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: colors.onSecondary,
            ),
          ),
        );

    return BrutalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CoinImage(
                url: coin.image,
                size: 52,
                fallbackText: coin.symbol,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      coin.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (coin.rank != null) tag('Rank #${coin.rank}'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              Formatter.price(coin.price),
              style: textTheme.displaySmall?.copyWith(
                color: colors.onSurface,
                fontFeatures: kNum,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ChangePill(value: coin.change24h, large: true),
              const SizedBox(width: 10),
              Text(
                'Past 24 hours',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CoinAbout extends StatelessWidget {
  const CoinAbout({super.key, required this.coin});

  final Coin coin;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BrutalCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About ${coin.name}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colors.onSurface,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            coin.description!,
            style: TextStyle(
              height: 1.5,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}