import 'package:awcrypt/core/widgets/ui_kit.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/utils/formatter.dart';
import '../../domain/entity/market_stats_entity.dart';

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: cs.onSurface, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: cs.onSurface,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

class MarketCapCard extends StatelessWidget {
  const MarketCapCard({super.key, required this.stats});

  final MarketStats stats;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final change = stats.marketCapChange24h;
    final zero = Formatter.isZeroChange(change);

    return _StatCard(
      color: cs.secondary,
      padding: const EdgeInsets.all(20),
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardLabel(
            icon: Icons.public_rounded,
            label: 'Total market cap',
            color: cs.onSecondary,
          ),
          const SizedBox(height: 10),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text(
              Formatter.compact(stats.totalMarketCap),
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: cs.onSecondary,
                    fontFeatures: kNum,
                  ),
            ),
          ),
          const SizedBox(height: 14),
          if (stats.totalMarketCap == null)
            Text(
              'Market cap data is not provided by Binance yet.',
              style: TextStyle(color: cs.onSecondary, fontSize: 12),
            ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: cs.inverseSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: cs.onSurface, width: 1.2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!zero)
                  Icon(
                    change! > 0
                        ? Icons.north_east_rounded
                        : Icons.south_east_rounded,
                    size: 15,
                    color: cs.onInverseSurface,
                  ),
                if (!zero) const SizedBox(width: 4),
                Text(
                  '${Formatter.percent(change)}  24h',
                  style: TextStyle(
                    color: cs.onInverseSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class VolumeCard extends StatelessWidget {
  const VolumeCard({super.key, required this.value});

  final double? value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return _StatCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardLabel(
            icon: Icons.bar_chart_rounded,
            label: '24h volume',
            color: cs.onSurfaceVariant,
          ),
          const SizedBox(height: 10),
          _ValueText(value: Formatter.compact(value)),
        ],
      ),
    );
  }
}

class DominanceCard extends StatelessWidget {
  const DominanceCard({super.key, required this.value});

  final double? value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return _StatCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardLabel(
            icon: Icons.currency_bitcoin,
            label: 'BTC dominance',
            color: cs.onSurfaceVariant,
            iconColor: AppColors.btc,
          ),
          const SizedBox(height: 10),
          _ValueText(
            value:
                value == null ? Formatter.na : '${value!.toStringAsFixed(2)}%',
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ((value ?? 0) / 100).clamp(0.0, 1.0),
              minHeight: 6,
              color: AppColors.btc,
              backgroundColor: cs.surfaceContainerHigh,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardLabel extends StatelessWidget {
  const _CardLabel({
    required this.icon,
    required this.label,
    required this.color,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor ?? color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _ValueText extends StatelessWidget {
  const _ValueText({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      alignment: Alignment.centerLeft,
      fit: BoxFit.scaleDown,
      child: Text(
        value,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              fontFeatures: kNum,
            ),
      ),
    );
  }
}
