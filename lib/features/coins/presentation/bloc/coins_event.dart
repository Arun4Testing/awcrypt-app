// ============================================================================
// File    : coins_event.dart
// Layer   : Presentation / Bloc
// Feature : Coins
// Purpose : Every user / system action the [CoinsBloc] can react to.
//           (part of coins_bloc.dart)
// ============================================================================

part of 'coins_bloc.dart';

/// Base class of all coins events.
sealed class CoinsEvent extends Equatable {
  const CoinsEvent();

  @override
  List<Object?> get props => [];
}

/// First load of the list - shows the shimmer / loading state.
class CoinsLoadRequested extends CoinsEvent {
  const CoinsLoadRequested();
}

/// Reloads the first page while keeping the current list on screen.
///
/// [completer] (optional) is completed when the refresh finishes so a
/// `RefreshIndicator` can await it.
class CoinsRefreshRequested extends CoinsEvent {
  const CoinsRefreshRequested({this.completer});
  final Completer<void>? completer;

  @override
  List<Object?> get props => [completer];
}

/// Refreshes only if the data is older than `AppConstants.refreshInterval`.
class CoinsRefreshIfStaleRequested extends CoinsEvent {
  const CoinsRefreshIfStaleRequested();
}

/// The search text changed (debounced before hitting the API).
class CoinsSearchChanged extends CoinsEvent {
  const CoinsSearchChanged(this.text);
  final String text;

  @override
  List<Object?> get props => [text];
}

/// The sort field changed.
class CoinsSortChanged extends CoinsEvent {
  const CoinsSortChanged(this.sort);
  final String sort;

  @override
  List<Object?> get props => [sort];
}

/// Flips ascending <-> descending.
class CoinsOrderToggled extends CoinsEvent {
  const CoinsOrderToggled();
}

/// The filter pill (all / gainers / losers / watchlisted) changed.
class CoinsFilterChanged extends CoinsEvent {
  const CoinsFilterChanged(this.filter);
  final String filter;

  @override
  List<Object?> get props => [filter];
}

/// Resets search, sort and filter to their defaults.
class CoinsFiltersCleared extends CoinsEvent {
  const CoinsFiltersCleared();
}

/// Loads the next page (infinite scroll). [retry] re-attempts after a failure.
class CoinsLoadMoreRequested extends CoinsEvent {
  const CoinsLoadMoreRequested({this.retry = false});
  final bool retry;

  @override
  List<Object?> get props => [retry];
}

/// Internal event fired after the search debounce elapses.
class _CoinsQueryApplied extends CoinsEvent {
  const _CoinsQueryApplied(this.query);
  final CoinsQuery query;

  @override
  List<Object?> get props => [query];
}
