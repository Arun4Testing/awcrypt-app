// ============================================================================
// File    : watchlist_state.dart
// Layer   : Presentation / Bloc
// Feature : Watchlist
// Purpose : States emitted by [WatchlistBloc]. Every state carries [ids] (the
//           source of truth for every star in the app) and [pending] (ids with
//           a request in flight).
//           (part of watchlist_bloc.dart)
// ============================================================================

part of 'watchlist_bloc.dart';

/// Base class of all watchlist states.
sealed class WatchlistState extends Equatable {
  const WatchlistState({this.ids = const {}, this.pending = const {}});

  /// Starred coin ids (source of truth for every star).
  final Set<String> ids;

  /// Ids with a request in flight (taps are disabled for them).
  final Set<String> pending;

  @override
  List<Object?> get props => [ids, pending];
}

/// Nothing requested yet.
class WatchlistInitial extends WatchlistState {
  const WatchlistInitial();
}

/// Loading the watchlist for the first time.
class WatchlistLoading extends WatchlistState {
  const WatchlistLoading({super.ids, super.pending});
}

/// Watchlist available. [isRefreshing] is true while a reload runs.
class WatchlistLoaded extends WatchlistState {
  const WatchlistLoaded({
    required this.coins,
    super.ids,
    super.pending,
    this.isRefreshing = false,
  });

  final List<Coin> coins;
  final bool isRefreshing;

  @override
  List<Object?> get props => [...super.props, coins, isRefreshing];
}

/// Loading failed and there is nothing to show.
class WatchlistError extends WatchlistState {
  const WatchlistError(this.message, {super.ids, super.pending});
  final String message;

  @override
  List<Object?> get props => [...super.props, message];
}
