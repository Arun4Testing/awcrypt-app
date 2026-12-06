
import 'package:awcrypt/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../bloc/market_stats_bloc.dart';
import 'market_stat_cards.dart';
import 'market_coin_section.dart';

class MarketStatsContent extends StatelessWidget {
  const MarketStatsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketStatsBloc, MarketState>(
      builder: (context, state) => switch (state) {
        MarketInitial() || MarketLoading() => const MarketSkeleton(),
        MarketError error => ErrorView(
            message: error.message,
            onRetry: () => context
                .read<MarketStatsBloc>()
                .add(const MarketStatsLoadRequested()),
          ),
        MarketLoaded loaded => _loaded(context, loaded),
      },
    );
  }

  Widget _loaded(BuildContext context, MarketLoaded state) {
    final cs = Theme.of(context).colorScheme;

    return RefreshIndicator(
      color: cs.onSecondary,
      backgroundColor: cs.secondary,
      onRefresh: _refresh,
      child: ListView(
        physics: kScrollPhysics,
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          RefreshBar(active: state.isRefreshing),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                MarketCapCard(stats: state.stats),
                const SizedBox(height: 12),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: VolumeCard(value: state.stats.volume24h),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DominanceCard(
                          value: state.stats.btcDominance,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          MarketCoinSection(
            title: 'Top 5 gainers',
            icon: Icons.trending_up_rounded,
            color: AppColors.up,
            coins: state.stats.gainers,
          ),
          MarketCoinSection(
            title: 'Top 5 losers',
            icon: Icons.trending_down_rounded,
            color: AppColors.down,
            coins: state.stats.losers,
          ),
        ],
      ),
    );
  }

  Future<void> _refresh() async {
  }
}
