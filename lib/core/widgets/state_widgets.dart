import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerScope extends StatelessWidget {
  const ShimmerScope({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: dark ? const Color(0xFF182032) : const Color(0xFFE6EAF3),
      highlightColor: dark ? const Color(0xFF263250) : const Color(0xFFF7F9FC),
      child: child,
    );
  }
}

class ShimmerBox extends StatelessWidget {
  const ShimmerBox(
      {super.key,
      this.width,
      required this.height,
      this.radius = 8,
      this.circle = false});
  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) => Container(
        width: circle ? height : width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle ? null : BorderRadius.circular(radius),
        ),
      );
}

/// Skeleton rows that mirror the real coin tile (same height = no jump when data lands).
class ShimmerList extends StatelessWidget {
  const ShimmerList({super.key, this.itemCount = 9});
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ShimmerScope(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemExtent: 76,
        itemCount: itemCount,
        itemBuilder: (_, __) => const Padding(
          padding: EdgeInsets.symmetric(horizontal: 28, vertical: 4),
          child: Row(children: [
            ShimmerBox(height: 40, circle: true),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(width: 110, height: 13),
                    SizedBox(height: 8),
                    ShimmerBox(width: 70, height: 10),
                  ]),
            ),
            Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ShimmerBox(width: 72, height: 13),
                  SizedBox(height: 8),
                  ShimmerBox(width: 48, height: 14, radius: 6),
                ]),
          ]),
        ),
      ),
    );
  }
}

class _IconBubble extends StatelessWidget {
  const _IconBubble({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 88,
        height: 88,
        decoration:
            BoxDecoration(shape: BoxShape.circle, color: color.withAlpha(28)),
        child: Icon(icon, size: 40, color: color),
      );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _IconBubble(icon: Icons.cloud_off_rounded, color: s.error),
          const SizedBox(height: 18),
          Text('Something went wrong',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(message,
              textAlign: TextAlign.center,
              style: TextStyle(color: s.onSurfaceVariant)),
          const SizedBox(height: 20),
          FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again')),
        ]),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView(
      {super.key,
      required this.icon,
      required this.title,
      this.message,
      this.actionLabel,
      this.onAction});
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _IconBubble(icon: icon, color: s.primary),
          const SizedBox(height: 18),
          Text(title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(message!,
                textAlign: TextAlign.center,
                style: TextStyle(color: s.onSurfaceVariant)),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: 20),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ]),
      ),
    );
  }
}

/// Coin logo. Binance provides no logos, so when [url] is null (always, for now)
/// a soft coloured circle with the coin's first letters is drawn; its colour is
/// derived from the symbol so every coin keeps the same colour.
class CoinImage extends StatelessWidget {
  const CoinImage(
      {super.key, required this.url, this.size = 32, this.fallbackText});
  final String? url;
  final double size;
  final String? fallbackText;

  @override
  Widget build(BuildContext context) {
    final label = (fallbackText ?? '?').trim();
    var h = 0;
    for (final u in label.codeUnits) {
      h = (h * 31 + u) & 0x7fffffff;
    }
    final hue = (h % 360).toDouble();
    final fg = HSLColor.fromAHSL(1, hue, 0.55, 0.36).toColor();
    final bg = HSLColor.fromAHSL(1, hue, 0.65, 0.92).toColor();
    final fallback = Container(
      color: bg,
      alignment: Alignment.center,
      child: Text(
        label.isEmpty
            ? '?'
            : label
                .substring(0, label.length > 2 ? 2 : label.length)
                .toUpperCase(),
        style: TextStyle(
            fontSize: size * 0.34, fontWeight: FontWeight.w800, color: fg),
      ),
    );
    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: (url == null || url!.isEmpty)
            ? fallback
            : fallback,
      ),
    );
  }
}
