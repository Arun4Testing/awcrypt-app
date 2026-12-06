// ============================================================================
// File    : market_stats_event.dart
// Layer   : Presentation / Bloc
// Feature : Market Stats
// Purpose : Events handled by [MarketStatsBloc].
//           (part of market_stats_bloc.dart)
// ============================================================================

part of 'market_stats_bloc.dart';

/// Base class of all market stats events.
sealed class MarketStatsEvent extends Equatable {
  const MarketStatsEvent();

  @override
  List<Object?> get props => [];
}

/// Loads (or reloads) the market statistics.
///
/// [completer] (optional) is completed when loading finishes so a
/// `RefreshIndicator` can await it.
class MarketStatsLoadRequested extends MarketStatsEvent {
  const MarketStatsLoadRequested({this.completer, this.refresh = false});
  final Completer<void>? completer;

  /// True for pull-to-refresh / tab re-entry: fetch fresh prices instead of a cached copy.
  final bool refresh;

  @override
  List<Object?> get props => [completer, refresh];
}
