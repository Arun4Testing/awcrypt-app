// ============================================================================
// File    : price_chart.dart
// Layer   : Presentation / Pages (widgets used by the coin details page)
// Feature : Coin Details
// Purpose : Price chart section - range tabs (1D/7D/1M/1Y) plus an fl_chart
//           line chart driven by [ChartBloc].
// ============================================================================

import 'dart:math' as math;

import 'package:awcrypt/core/widgets/ui_kit.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/utils/formatter.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../domain/entity/chart_point_entity.dart';
import '../../domain/entity/chart_range_entity.dart';
import '../bloc/chart_bloc.dart';

/// Card with the range tabs and the chart. Reads [ChartBloc] from context and
/// handles loading / error / loaded states itself.
class PriceChartSection extends StatelessWidget {
  const PriceChartSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return BlocBuilder<ChartBloc, ChartState>(
      builder: (context, s) {
        final bloc = context.read<ChartBloc>();
        final points = switch (s) {
          ChartLoaded() => s.points,
          ChartLoading() => s.previous,
          _ => null,
        };
        final loading = s is ChartLoading;

        final Widget content;
        if (s is ChartError) {
          content = ErrorView(
            message: s.message,
            onRetry: () => bloc.add(const ChartLoadRequested()),
          );
        } else if (points == null) {
          content = Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: cs.onSurface,
            ),
          );
        } else {
          // Keep the old chart visible while a new range loads: no flicker, the line morphs.
          content = Stack(children: [
            AnimatedOpacity(
              opacity: loading ? 0.35 : 1,
              duration: const Duration(milliseconds: 200),
              child: PriceChart(points: points, range: s.range),
            ),
            if (loading)
              Center(
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: cs.onSurface,
                  ),
                ),
              ),
          ]);
        }

        return Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: cs.onSurface, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: cs.onSurface,
                offset: const Offset(2, 3),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _RangeTabs(
                selected: s.range,
                onChanged: (r) {
                  if (r == s.range) return;
                  HapticFeedback.selectionClick();
                  bloc.add(ChartRangeChanged(r));
                },
              ),
              const SizedBox(height: 14),
              SizedBox(height: 270, child: content),
            ],
          ),
        );
      },
    );
  }
}

/// Segmented control with a sliding pill.
class _RangeTabs extends StatelessWidget {
  const _RangeTabs({required this.selected, required this.onChanged});
  final ChartRange selected;
  final ValueChanged<ChartRange> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    const ranges = ChartRange.values;
    final n = ranges.length;
    final i = selected.index;
    return Container(
      height: 42,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: s.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: s.onSurface, width: 1.5),
      ),
      child: Stack(children: [
        AnimatedAlign(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          alignment: Alignment(n == 1 ? 0 : -1 + 2 * i / (n - 1), 0),
          child: FractionallySizedBox(
            widthFactor: 1 / n,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: s.secondary,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: s.onSurface, width: 1.2),
              ),
            ),
          ),
        ),
        Row(children: [
          for (final r in ranges)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(r),
                child: Center(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          r == selected ? FontWeight.w800 : FontWeight.w700,
                      color: r == selected ? s.onSecondary : s.onSurfaceVariant,
                    ),
                    child: Text(r.label),
                  ),
                ),
              ),
            ),
        ]),
      ]),
    );
  }
}

/// Reduces [p] to at most [max] evenly spaced points.
List<ChartPoint> _downsample(List<ChartPoint> p, [int max = 240]) {
  if (p.length <= max) return p;
  final step = (p.length - 1) / (max - 1);
  return [for (var i = 0; i < max; i++) p[(i * step).round()]];
}

/// The line chart itself: low / high labels, touch tooltip and gradient fill.
class PriceChart extends StatelessWidget {
  const PriceChart({super.key, required this.points, required this.range});
  final List<ChartPoint> points;
  final ChartRange range;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (points.isEmpty) {
      return Center(
        child: Text(
          'No chart data available.',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
    }
    if (points.length == 1) {
      return Center(
        child: Text(
          'Only one data point: ${Formatter.price(points.first.price)}',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
    }

    // A few hundred points look identical on a phone screen but cost far more to paint.
    final data = _downsample(points);
    final prices = points.map((p) => p.price);
    final minP = prices.reduce(math.min);
    final maxP = prices.reduce(math.max);
    // Flat line: pad the Y axis so the line is not drawn on the border.
    final pad = maxP == minP
        ? (maxP == 0 ? 1.0 : maxP.abs() * 0.05)
        : (maxP - minP) * 0.1;
    final up = points.last.price >= points.first.price;
    final color = up ? AppColors.up : AppColors.down;
    final df = range == ChartRange.d1
        ? DateFormat('MMM d, HH:mm')
        : DateFormat('MMM d, y');
    final small = TextStyle(
      fontSize: 12,
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w700,
      fontFeatures: kNum,
    );

    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Flexible(
          child: Text(
            'Low  ${Formatter.price(minP)}',
            overflow: TextOverflow.ellipsis,
            style: small,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            'High  ${Formatter.price(maxP)}',
            overflow: TextOverflow.ellipsis,
            style: small,
          ),
        ),
      ]),
      const SizedBox(height: 8),
      Expanded(
        child: LineChart(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          LineChartData(
            minX: 0,
            maxX: (data.length - 1).toDouble(),
            minY: minP - pad,
            maxY: maxP + pad,
            titlesData: const FlTitlesData(show: false),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) => FlLine(
                color: scheme.outlineVariant.withAlpha(150),
                strokeWidth: 1,
                dashArray: [4, 6],
              ),
            ),
            lineTouchData: LineTouchData(
              handleBuiltInTouches: true,
              getTouchedSpotIndicator: (bar, idxs) => [
                for (final _ in idxs)
                  TouchedSpotIndicatorData(
                    FlLine(
                      color: color.withAlpha(140),
                      strokeWidth: 1.2,
                      dashArray: [4, 4],
                    ),
                    const FlDotData(show: true),
                  ),
              ],
              touchTooltipData: LineTouchTooltipData(
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                getTooltipColor: (_) => scheme.inverseSurface,
                getTooltipItems: (spots) => spots.map((s) {
                  final p = data[s.x.toInt().clamp(0, data.length - 1)];
                  return LineTooltipItem(
                    '${Formatter.price(p.price)}\n${df.format(p.time)}',
                    TextStyle(
                      color: scheme.onInverseSurface,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  );
                }).toList(),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: [
                  for (var i = 0; i < data.length; i++)
                    FlSpot(i.toDouble(), data[i].price)
                ],
                isCurved: true,
                curveSmoothness: 0.2,
                preventCurveOverShooting: true,
                color: color,
                barWidth: 2.6,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [color.withAlpha(80), color.withAlpha(0)],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ]);
  }
}
