// ============================================================================
// File    : watchlist_event.dart
// Layer   : Presentation / Bloc
// Feature : Watchlist
// Purpose : Events handled by [WatchlistBloc].
//           (part of watchlist_bloc.dart)
// ============================================================================

part of 'watchlist_bloc.dart';

/// Base class of all watchlist events.
sealed class WatchlistEvent extends Equatable {
  const WatchlistEvent();

  @override
  List<Object?> get props => [];
}

/// Loads (or reloads) the watchlist from the server.
///
/// [completer] (optional) is completed when loading finishes so a
/// `RefreshIndicator` can await it.
class WatchlistLoadRequested extends WatchlistEvent {
  const WatchlistLoadRequested({this.completer});
  final Completer<void>? completer;

  @override
  List<Object?> get props => [completer];
}

/// Adds [coin] to the watchlist, or removes it if it is already there.
/// Applied optimistically and rolled back if the request fails.
class WatchlistToggled extends WatchlistEvent {
  const WatchlistToggled(this.coin);
  final Coin coin;

  @override
  List<Object?> get props => [coin];
}
