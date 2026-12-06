// ============================================================================
// File    : splash_page.dart
// Layer   : Presentation / Pages
// Feature : Splash
// Purpose : Launch screen. Plays a short logo animation while the first market
//           data is fetched from Binance, then opens the home screen (Coins tab).
// ============================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure.dart';
import '../../../coins/domain/entity/coins_query_entity.dart';
import '../../../coins/domain/usecase/get_coins_usecase.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100));
  late final Animation<double> _scale =
      CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
  late final Animation<double> _fade = CurvedAnimation(
      parent: _ctrl, curve: const Interval(0, 0.6, curve: Curves.easeOut));

  @override
  void initState() {
    super.initState();
    _ctrl.forward();
    _boot();
  }

  /// Warms the market-data cache so the Coins tab appears already filled.
  /// A failure is ignored here: the Coins tab shows its own error state with Retry.
  Future<void> _warmUp() async {
    try {
      await sl<GetCoinsUseCase>()(
              const GetCoinsParams(page: 1, limit: 1, query: CoinsQuery()))
          .timeout(const Duration(seconds: 6));
    } on Failure {
      // handled by the Coins tab
    } on TimeoutException {
      // slow network: do not hold the splash
    }
  }

  Future<void> _boot() async {
    await Future.wait([
      Future<void>.delayed(AppConstants.splashMinDuration),
      _warmUp(),
    ]);
    if (!mounted) return;
    context.go('/home');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Stack(children: [
          Center(
            child: FadeTransition(
              opacity: _fade,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                ScaleTransition(
                  scale: _scale,
                  child: Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      color: cs.secondary,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: cs.onSurface, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: cs.onSurface,
                          offset: const Offset(4, 5),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: Image.asset(
                        'assets/images/awcryptpng.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: cs.secondary,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: cs.onSurface, width: 1.2),
                  ),
                  child: Text(
                    'LIVE MARKETS',
                    style: TextStyle(
                      color: cs.onSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'AwCrypt',
                  style: tt.displaySmall?.copyWith(
                    color: cs.onSurface,
                    fontSize: 34,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Live crypto prices',
                  style: TextStyle(
                    color: cs.onSurfaceVariant,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ]),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 56,
            child: FadeTransition(
              opacity: _fade,
              child: Center(
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    color: cs.onSurface,
                    backgroundColor: cs.surfaceContainerHigh,
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
