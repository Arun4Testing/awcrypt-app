import 'package:awcrypt/features/coin_details/presentation/widgets/coin_statistics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../bloc/details_bloc.dart';
import '../pages/price_chart.dart';
import 'coin_details_widgets.dart';
import 'details_skeleton.dart';

class CoinDetailsContent extends StatelessWidget {
  const CoinDetailsContent({
    super.key,
    required this.onRefresh,
  });

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BlocBuilder<DetailsBloc, DetailsState>(
      builder: (context, state) => switch (state) {
        DetailsInitial() || DetailsLoading() => const DetailsSkeleton(),
        DetailsError error => ErrorView(
            message: error.message,
            onRetry: () =>
                context.read<DetailsBloc>().add(const DetailsLoadRequested()),
          ),
        DetailsLoaded loaded => RefreshIndicator(
            color: colors.onSecondary,
            backgroundColor: colors.secondary,
            onRefresh: onRefresh,
            child: CustomScrollView(
              physics: kScrollPhysics,
              slivers: [
                SliverToBoxAdapter(
                  child: RefreshBar(active: loaded.isRefreshing),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: CoinHeader(coin: loaded.coin),
                  ),
                ),
                const SliverPadding(
                  padding: EdgeInsets.fromLTRB(12, 18, 12, 0),
                  sliver: SliverToBoxAdapter(
                    child: PriceChartSection(),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      'Statistics',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  sliver: CoinStatistics(coin: loaded.coin),
                ),
                if ((loaded.coin.description ?? '').isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(12, 22, 12, 0),
                    sliver: SliverToBoxAdapter(
                      child: CoinAbout(coin: loaded.coin),
                    ),
                  ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 32),
                ),
              ],
            ),
          ),
      },
    );
  }
}
