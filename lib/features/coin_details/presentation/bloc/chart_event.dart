// ============================================================================
// File    : chart_event.dart
// Layer   : Presentation / Bloc
// Feature : Coin Details
// Purpose : Events handled by [ChartBloc]. (part of chart_bloc.dart)
// ============================================================================

part of 'chart_bloc.dart';

/// Base class of all chart events.
sealed class ChartEvent extends Equatable {
  const ChartEvent();

  @override
  List<Object?> get props => [];
}

/// Loads (or reloads) the chart for the range that is currently selected.
///
/// [completer] (optional) is completed when loading finishes so a
/// `RefreshIndicator` can await it.
class ChartLoadRequested extends ChartEvent {
  const ChartLoadRequested({this.completer});
  final Completer<void>? completer;

  @override
  List<Object?> get props => [completer];
}

/// The user picked a different time range tab.
class ChartRangeChanged extends ChartEvent {
  const ChartRangeChanged(this.range);
  final ChartRange range;

  @override
  List<Object?> get props => [range];
}
