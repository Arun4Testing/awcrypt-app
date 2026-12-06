import 'package:flutter/material.dart';
import '../theme/theme.dart';
import '../utils/formatter.dart';

/// Bouncy + always scrollable: pull-to-refresh works on short lists too.
const kScrollPhysics = BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

/// Equal-width digits so prices don't jitter when they update.
const kNum = <FontFeature>[FontFeature.tabularFigures()];

/// Rounded surface used for every card in the app.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radius = 24});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: s.surfaceContainer,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: s.outlineVariant),
        boxShadow: [BoxShadow(color: s.primary.withAlpha(14), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: child,
    );
  }
}

/// 24h change as a tinted pill.
class ChangePill extends StatelessWidget {
  const ChangePill({super.key, required this.value, this.large = false});
  final double? value;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final c = changeColor(context, value);
    final zero = Formatter.isZeroChange(value);
    final arrow = zero ? null : (value! > 0 ? Icons.arrow_drop_up_rounded : Icons.arrow_drop_down_rounded);
    return Container(
      padding: EdgeInsets.fromLTRB(arrow != null && large ? 4 : (large ? 10 : 7), large ? 4 : 3, large ? 10 : 7, large ? 4 : 3),
      decoration: BoxDecoration(color: c.withAlpha(zero ? 28 : 36), borderRadius: BorderRadius.circular(large ? 10 : 8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (arrow != null && large) Icon(arrow, size: 22, color: c),
        Text(
          Formatter.percent(value),
          style: TextStyle(color: c, fontSize: large ? 15 : 12, fontWeight: FontWeight.w700, fontFeatures: kNum),
        ),
      ]),
    );
  }
}

/// Thin progress line that always reserves its 2px, so toggling it never shifts the list.
class RefreshBar extends StatelessWidget {
  const RefreshBar({super.key, required this.active});
  final bool active;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: 2, child: active ? const LinearProgressIndicator(minHeight: 2) : null);
}
