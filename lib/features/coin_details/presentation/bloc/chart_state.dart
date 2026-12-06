// ============================================================================
// File    : chart_state.dart
// Layer   : Presentation / Bloc
// Feature : Coin Details
// Purpose : States emitted by [ChartBloc]. The chart has its own loading /
//           error state so it never blocks the rest of the details page.
//           (part of chart_bloc.dart)
// ============================================================================

part of 'chart_bloc.dart';

/// Base class of all chart states. Every state knows the selected [range].
sealed class ChartState extends Equatable {
  const ChartState(this.range);
  final ChartRange range;

  @override
  List<Object?> get props => [range];
}

/// Nothing requested yet.
class ChartInitial extends ChartState {
  const ChartInitial(super.range);
}

/// Loading points for [range].
class ChartLoading extends ChartState {
  /// [previous] holds the points of the previous range so the chart can stay
  /// on screen (dimmed) while loading.
  const ChartLoading(super.range, {this.previous});
  final List<ChartPoint>? previous;

  @override
  List<Object?> get props => [range, previous];
}

/// Points loaded.
class ChartLoaded extends ChartState {
  const ChartLoaded(super.range, this.points);
  final List<ChartPoint> points;

  @override
  List<Object?> get props => [range, points];
}

/// Loading failed.
class ChartError extends ChartState {
  const ChartError(super.range, this.message);
  final String message;

  @override
  List<Object?> get props => [range, message];
}
