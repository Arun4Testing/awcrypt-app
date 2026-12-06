import 'package:awcrypt/features/coin_details/presentation/pages/coin_details_page.dart';
import 'package:awcrypt/features/coins/domain/entity/coin_entity.dart';
import 'package:awcrypt/features/splash/presentation/pages/splash_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'home_shell.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashPage()),
    GoRoute(
      path: '/home',
      // Soft cross-fade from the splash screen into the app.
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const HomeShell(),
        transitionDuration: const Duration(milliseconds: 450),
        transitionsBuilder: (context, animation, secondary, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    ),
    GoRoute(
      path: '/coin/:id',
      builder: (context, state) => CoinDetailsPage(
        key: ValueKey(state.pathParameters['id']!),
        id: state.pathParameters['id']!,
        initial: state.extra is Coin ? state.extra as Coin : null,
      ),
    ),
  ],
);
