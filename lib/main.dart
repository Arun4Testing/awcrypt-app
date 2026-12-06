import 'package:awcrypt/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection.dart';
import 'core/router.dart';
import 'core/theme/theme.dart';
import 'core/utils/messenger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDI();
  runApp(const AwCryptApp());
}

class AwCryptApp extends StatelessWidget {
  const AwCryptApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<WatchlistBloc>(
          create: (_) => sl<WatchlistBloc>()..add(const WatchlistLoadRequested()),
        ),
        // other global blocs go here
      ],
      child: MaterialApp.router(
        title: 'AwCrypt',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.light),
        themeMode: ThemeMode.system,
        scaffoldMessengerKey: messengerKey,
        routerConfig: appRouter,
        // Big accessibility font sizes would overflow fixed-height rows; cap them.
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: 0.9,
          maxScaleFactor: 1.15,
          child: child!,
        ),
      ),
    );
  }
}