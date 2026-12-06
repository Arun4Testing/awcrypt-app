import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../bloc/coins_bloc.dart';
import '../pages/coin_tile.dart';

class CoinsContent extends StatelessWidget {
  const CoinsContent({
    super.key,
    required this.scrollController,
    required this.onRefresh,
    required this.onClear,
  });

  final ScrollController scrollController;
  final Future<void> Function() onRefresh;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CoinsBloc, CoinsState>(
      builder: (context, state) => switch (state) {
        CoinsInitial() || CoinsLoading() => const ShimmerList(),
        CoinsError() => ErrorView(
            message: state.message,
            onRetry: () =>
                context.read<CoinsBloc>().add(const CoinsLoadRequested()),
          ),
        CoinsLoaded() => _loaded(context, state),
      },
    );
  }

  Widget _loaded(BuildContext context, CoinsLoaded state) {
    final cs = Theme.of(context).colorScheme;

    if (state.coins.isEmpty) {
      return Column(
        children: [
          RefreshBar(active: state.isRefreshing),
          Expanded(
            child: EmptyView(
              icon: Icons.search_off_rounded,
              title: 'No coins match',
              message: 'Try a different search or clear your filters.',
              actionLabel: 'Clear filters',
              onAction: onClear,
            ),
          ),
        ],
      );
    }

    final bloc = context.read<CoinsBloc>();

    return Column(
      children: [
        RefreshBar(active: state.isRefreshing),
        if (state.stale) const _StaleBanner(),
        Expanded(
          child: RefreshIndicator(
            color: cs.onSecondary,
            backgroundColor: cs.secondary,
            onRefresh: onRefresh,
            child: ListView.builder(
              controller: scrollController,
              physics: kScrollPhysics,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              itemExtent: CoinTile.height,
              padding: const EdgeInsets.only(top: 8, bottom: 16),
              itemCount: state.coins.length +
                  ((state.hasMore || state.loadMoreFailed) ? 1 : 0),
              itemBuilder: (context, index) {
                if (index < state.coins.length) {
                  final coin = state.coins[index];
                  return CoinTile(
                    key: ValueKey(coin.id),
                    coin: coin,
                  );
                }

                if (state.loadMoreFailed) {
                  return _LoadMoreError(
                    onRetry: () => bloc.add(
                      const CoinsLoadMoreRequested(retry: true),
                    ),
                  );
                }

                return const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _StaleBanner extends StatelessWidget {
  const _StaleBanner();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 2),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: cs.secondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.onSurface, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(Icons.wifi_off_rounded, size: 16, color: cs.onSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Showing cached data - live prices are temporarily unavailable.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: cs.onSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadMoreError extends StatelessWidget {
  const _LoadMoreError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Flexible(
          child: Text('Could not load more coins.'),
        ),
        const SizedBox(width: 10),
        TextButton(
          onPressed: onRetry,
          child: Text(
            'Retry',
            style: TextStyle(
              color: cs.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
