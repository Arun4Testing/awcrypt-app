// ============================================================================
// File    : market_stats_state.dart
// Layer   : Presentation / Bloc
// Feature : Market Stats
// Purpose : States emitted by [MarketStatsBloc].
//           (part of market_stats_bloc.dart)
// ============================================================================

part of 'market_stats_bloc.dart';

/// Base class of all market stats states.
sealed class MarketState extends Equatable {
  const MarketState();

  @override
  List<Object?> get props => [];
}

/// Nothing requested yet.
class MarketInitial extends MarketState {
  const MarketInitial();
}

/// Loading for the first time (skeleton shown).
class MarketLoading extends MarketState {
  const MarketLoading();
}

/// Stats available. [isRefreshing] is true while a reload runs in background.
class MarketLoaded extends MarketState {
  const MarketLoaded(this.stats, {this.isRefreshing = false});

  final MarketStats stats;
  final bool isRefreshing;

  @override
  List<Object?> get props => [stats, isRefreshing];
}

/// Loading failed and there is nothing to show.
class MarketError extends MarketState {
  const MarketError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
