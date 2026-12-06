import 'package:awcrypt/features/coins/presentation/pages/coins_page.dart';
import 'package:awcrypt/features/market_stats/presentation/pages/market_stats_page.dart';
import 'package:awcrypt/features/watchlist/presentation/pages/watchlist_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/theme.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  late final PageController _pageController = PageController();

  static const _titles = ['AwCrypt', 'Coins', 'Watchlist'];

  void _go(int index) {
    if (index == _index) return;

    HapticFeedback.selectionClick();

    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int index) {
    if (_index == index) return;

    HapticFeedback.selectionClick();

    setState(() => _index = index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background image: full screen, behind everything.
          Positioned.fill(
            child: Image.asset(
              'assets/images/background.png',
              fit: BoxFit.cover,
            ),
          ),
      
          Scaffold(
            backgroundColor: Colors.transparent, // no scaffold color
            appBar: AppBar(
              backgroundColor: Colors.transparent, // let the image show through
              toolbarHeight: 64,
              title: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _index == 0
                    ? const _Brand(key: ValueKey('brand'))
                    : Text(
                        _titles[_index],
                        style: const TextStyle(fontFamily: 'SpaceGrotesk'),
                        key: ValueKey(_index),
                      ),
              ),
            ),
      
            // Page order matches _titles: 0 Market, 1 Coins, 2 Watchlist.
            body: PageView(
              controller: _pageController,
              onPageChanged: _onPageChanged,
              children: [
                MarketStatsPage(active: _index == 0),
                CoinsPage(active: _index == 1),
                WatchlistPage(
                  active: _index == 2,
                  onBrowse: () => _go(1), // jump to Coins
                ),
              ],
            ),
      
            // Small page indicator instead of bottom navigation.
            bottomNavigationBar: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 20, top: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (index) {
                    final selected = _index == index;
      
                    return GestureDetector(
                      onTap: () => _go(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: selected ? 24 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: selected
                              ? scheme.primary
                              : scheme.onSurface.withAlpha(55),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: AppColors.brandGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/images/awcryptpng.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Text('AwCrypt'),
      ],
    );
  }
}
