// ============================================================================
// File    : coin_tile.dart
// Layer   : Presentation / Pages (widgets used by the coins page)
// Feature : Coins
// Purpose : Single list row for a coin, including the watchlist [StarButton]
//           and the price flash animation.
// ============================================================================

import 'dart:async';

import 'package:awcrypt/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/utils/formatter.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../domain/entity/coin_entity.dart';

/// Tappable star that adds / removes a coin from the watchlist.
class StarButton extends StatelessWidget {
  const StarButton({super.key, required this.coin});
  final Coin coin;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      buildWhen: (a, b) =>
          a.ids.contains(coin.id) != b.ids.contains(coin.id) ||
          a.pending.contains(coin.id) != b.pending.contains(coin.id),
      builder: (context, s) {
        final on = s.ids.contains(coin.id);
        final busy = s.pending.contains(coin.id);
        return SizedBox(
          width: 44,
          height: 44,
          child: IconButton(
            padding: EdgeInsets.zero,
            tooltip: on ? 'Remove from watchlist' : 'Add to watchlist',
            onPressed: busy
                ? null
                : () {
                    HapticFeedback.lightImpact();
                    context.read<WatchlistBloc>().add(WatchlistToggled(coin));
                  },
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: Icon(
                on ? Icons.star_rounded : Icons.star_outline_rounded,
                key: ValueKey(on),
                size: 24,
                color: on ? AppColors.gold : cs.onSurfaceVariant,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Price text that briefly glows green/red when the live price ticks up/down.
class _FlashPrice extends StatefulWidget {
  const _FlashPrice({required this.price, required this.style});
  final double? price;
  final TextStyle? style;

  @override
  State<_FlashPrice> createState() => _FlashPriceState();
}

class _FlashPriceState extends State<_FlashPrice> {
  Color? _flash;
  Timer? _timer;

  @override
  void didUpdateWidget(covariant _FlashPrice old) {
    super.didUpdateWidget(old);
    final a = old.price, b = widget.price;
    if (a != null && b != null && a != b) {
      _flash = b > a ? AppColors.up : AppColors.down;
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 700), () {
        if (mounted) setState(() => _flash = null);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: (_flash ?? cs.surface).withAlpha(_flash == null ? 0 : 46),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        Formatter.price(widget.price),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: widget.style,
      ),
    );
  }
}

/// One row of the coin list: logo, name / rank / market cap, live price,
/// 24h change and the watchlist star. Tapping opens the coin detail page.
class CoinTile extends StatelessWidget {
  const CoinTile({super.key, required this.coin});
  final Coin coin;

  static const double height = 80;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cs.onSurface, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: cs.onSurface,
                offset: const Offset(2, 3),
                blurRadius: 0,
              ),
            ],
          ),
          child: Material(
            color: cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.hardEdge,
            child: InkWell(
              onTap: () => context.push('/coin/${coin.id}', extra: coin),
              child: Padding(
                padding: const EdgeInsets.only(left: 12, right: 4),
                child: Row(children: [
                  CoinImage(
                      url: coin.image, size: 40, fallbackText: coin.symbol),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          coin.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.titleSmall?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(children: [
                          if (coin.rank != null)
                            Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: cs.inverseSurface,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '#${coin.rank}',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onInverseSurface,
                                ),
                              ),
                            ),
                          Flexible(
                            child: Text(
                              coin.marketCap != null
                                  ? Formatter.compact(coin.marketCap)
                                  : 'Vol ${Formatter.compact(coin.volume24h)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ]),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 118),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _FlashPrice(
                          price: coin.price,
                          style: t.titleSmall?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                            fontFeatures: kNum,
                          ),
                        ),
                        const SizedBox(height: 3),
                        ChangePill(value: coin.change24h),
                      ],
                    ),
                  ),
                  StarButton(coin: coin),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
