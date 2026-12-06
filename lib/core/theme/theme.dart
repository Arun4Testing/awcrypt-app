import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../utils/formatter.dart';

class AppColors {
  static const up = Color(0xFF16A34A);
  static const down = Color(0xFFEF4444);
  static const gold = Color(0xFFF59E0B);
  static const btc = Color(0xFF22C55E);
  static const lime = Color(0xFFB8F53B);
  static const ink = Color(0xFF111111);
  static const cream = Color.fromARGB(255, 204, 198, 162);
  static const brand = Color(0xFF16A34A);
  static const brand2 = lime;
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [lime, up],
  );
}

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final seed = ColorScheme.fromSeed(
    seedColor: dark ? AppColors.lime : AppColors.ink,
    brightness: b,
  );

  final scheme = dark
      ? seed.copyWith(    
          primary: AppColors.lime,
          onPrimary: AppColors.ink,
          primaryContainer: const Color(0xFF233012),
          onPrimaryContainer: AppColors.lime,
          secondary: AppColors.lime,
          onSecondary: AppColors.ink,
          secondaryContainer: const Color(0xFF233012),
          onSecondaryContainer: AppColors.lime,
          surface: const Color(0xFF121210),
          onSurface: AppColors.cream,
          onSurfaceVariant: const Color(0xFFC7C5BC),
          surfaceTint: Colors.transparent,
          surfaceContainerLowest: const Color(0xFF0B0B0A),
          surfaceContainerLow: const Color(0xFF161614),
          surfaceContainer: const Color(0xFF1C1C19),
          surfaceContainerHigh: const Color(0xFF242420),
          surfaceContainerHighest: const Color(0xFF2D2D28),
          outline: AppColors.cream,
          outlineVariant: const Color(0xFF3A3A34),
          inverseSurface: AppColors.cream,
          onInverseSurface: AppColors.ink,
        )
      : seed.copyWith(
          primary: AppColors.ink,
          onPrimary: Colors.white,
          primaryContainer: AppColors.lime,
          onPrimaryContainer: AppColors.ink,
          secondary: AppColors.lime,
          onSecondary: AppColors.ink,
          secondaryContainer: AppColors.lime,
          onSecondaryContainer: AppColors.ink,
          surface: AppColors.cream,
          onSurface: AppColors.ink,
          onSurfaceVariant: const Color(0xFF555555),
          surfaceTint: Colors.transparent,
          surfaceContainerLowest: const Color.fromARGB(255, 185, 181, 194),
          surfaceContainerLow: const Color(0xFFFAF9F5),
          surfaceContainer: Colors.white,
          surfaceContainerHigh: const Color(0xFFEFECE2),
          surfaceContainerHighest: const Color(0xFFE6E2D5),
          outline: AppColors.ink,
          outlineVariant: const Color(0xFFD5D1C5),
          inverseSurface: AppColors.ink,
          onInverseSurface: Colors.white,
        );

  return ThemeData(
    fontFamily: 'SpaceGrotesk',
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    // Ripple (not the shader-based sparkle) = no first-tap shader compile jank.
    splashFactory: InkRipple.splashFactory,
    splashColor: scheme.secondary.withAlpha(48),
    highlightColor: Colors.transparent,
    // Cupertino slide + edge swipe-back on every platform.
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
    textTheme: const TextTheme(
    displaySmall: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -1),
      headlineMedium:
          TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.6),
      titleLarge: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.4),
      titleMedium: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.2),
      titleSmall: TextStyle(fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        fontFamily: 'SpaceGrotesk',
        color: scheme.onSurface,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 70,
      elevation: 0,
      backgroundColor: scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.secondary,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.onSurface, width: 1.5),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith((st) {
     final sel = st.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: sel ? FontWeight.w700 : FontWeight.w600, // <-- w700
          color: sel ? scheme.onSurface : scheme.onSurfaceVariant,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((st) => IconThemeData(
            size: 24,
            color: st.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
          )),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: TextStyle(
        color: scheme.onInverseSurface,
        fontWeight: FontWeight.w700,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.onSurface, width: 1.5),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: scheme.onSurface, width: 1.5),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.onSurface,
      linearTrackColor: Colors.transparent,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.secondary,
        foregroundColor: scheme.onSecondary,
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.onSurface, width: 1.5),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
  );
}

Color changeColor(BuildContext context, double? v) {
  if (Formatter.isZeroChange(v)) {
    return Theme.of(context).colorScheme.onSurfaceVariant;
  }
  return v! > 0 ? AppColors.up : AppColors.down;
}
