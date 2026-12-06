// ============================================================================
// File    : watchlist_page.dart
// Layer   : Presentation / Pages
// Feature : Watchlist
// Purpose : Watchlist screen. Reads the app-wide [WatchlistBloc] from context,
//           dispatches load / toggle events and renders the resulting
//           [WatchlistState] (shimmer, error, empty view, swipeable list).
// ============================================================================

import 'dart:async';

import 'package:awcrypt/features/coins/presentation/pages/coin_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../bloc/watchlist_bloc.dart';

/// Watchlist page: the user's starred coins with swipe-to-remove, pull to
/// refresh and periodic price refresh.
///
/// [active] is true while this tab is visible. [onBrowse] switches to the
/// coins tab from the empty view.
class WatchlistPage extends StatefulWidget {
  const WatchlistPage(
      {super.key, required this.active, required this.onBrowse});
  final bool active;
  final VoidCallback onBrowse;

  @override
  State<WatchlistPage> createState() => _WatchlistPageState();
}

/// State: runs the periodic refresh timer while the tab is active.
class _WatchlistPageState extends State<WatchlistPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(AppConstants.refreshInterval, (_) {
      if (widget.active && mounted) {
        context.read<WatchlistBloc>().add(const WatchlistLoadRequested());
      }
    });
  }

  @override
  void didUpdateWidget(covariant WatchlistPage old) {
    super.didUpdateWidget(old);
    // Fresh prices on tab open.
    if (widget.active && !old.active) {
      context.read<WatchlistBloc>().add(const WatchlistLoadRequested());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Pull-to-refresh: completes when the bloc finishes loading.
  Future<void> _onRefresh(WatchlistBloc bloc) {
    final completer = Completer<void>();
    bloc.add(WatchlistLoadRequested(completer: completer));
    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bloc = context.read<WatchlistBloc>();
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      buildWhen: (a, b) =>
          a.runtimeType != b.runtimeType ||
          (a is WatchlistLoaded &&
              b is WatchlistLoaded &&
              (a.coins != b.coins || a.isRefreshing != b.isRefreshing)) ||
          (b is WatchlistError),
      builder: (context, s) {
        return switch (s) {
          WatchlistInitial() || WatchlistLoading() => const ShimmerList(),
          WatchlistError() => ErrorView(
              message: s.message,
              onRetry: () => bloc.add(const WatchlistLoadRequested()),
            ),
          WatchlistLoaded() => s.coins.isEmpty
              ? EmptyView(
                  icon: Icons.star_outline_rounded,
                  title: 'Your watchlist is empty',
                  message: 'Tap the star on any coin to track it here.',
                  actionLabel: 'Browse coins',
                  onAction: widget.onBrowse,
                )
              : Column(children: [
                  RefreshBar(active: s.isRefreshing),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: cs.secondary,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: cs.onSurface, width: 1.2),
                        ),
                        child: Text(
                          '${s.coins.length} ${s.coins.length == 1 ? 'coin' : 'coins'}'
                              .toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: cs.onSecondary,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.swipe_left_rounded,
                        size: 16,
                        color: cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Swipe to remove',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child:
                        Divider(height: 1, thickness: 1, color: cs.onSurface),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      color: cs.onSecondary,
                      backgroundColor: cs.secondary,
                      onRefresh: () => _onRefresh(bloc),
                      child: ListView.builder(
                        physics: kScrollPhysics,
                        itemExtent: CoinTile.height,
                        padding: const EdgeInsets.only(top: 8, bottom: 16),
                        itemCount: s.coins.length,
                        itemBuilder: (context, i) {
                          final coin = s.coins[i];
                          return Dismissible(
                            key: ValueKey(coin.id),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (_) async =>
                                !bloc.state.pending.contains(coin.id),
                            background: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 5,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.down,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: cs.onSurface,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: cs.onSurface,
                                      offset: const Offset(2, 3),
                                      blurRadius: 0,
                                    ),
                                  ],
                                ),
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 22),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Remove',
                                      style: TextStyle(
                                        color: cs.onError,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.delete_outline_rounded,
                                      color: cs.onError,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            onDismissed: (_) {
                              HapticFeedback.mediumImpact();
                              bloc.add(WatchlistToggled(coin));
                            },
                            child: CoinTile(coin: coin),
                          );
                        },
                      ),
                    ),
                  ),
                ]),
        };
      },
    );
  }
}
