// ============================================================================
// File    : details_state.dart
// Layer   : Presentation / Bloc
// Feature : Coin Details
// Purpose : States emitted by [DetailsBloc]. (part of details_bloc.dart)
// ============================================================================

part of 'details_bloc.dart';

/// Base class of all details states.
sealed class DetailsState extends Equatable {
  const DetailsState();

  @override
  List<Object?> get props => [];
}

/// Nothing loaded yet and no initial coin was supplied.
class DetailsInitial extends DetailsState {
  const DetailsInitial();
}

/// Loading the coin for the first time (skeleton shown).
class DetailsLoading extends DetailsState {
  const DetailsLoading();
}

/// Coin available. [isRefreshing] is true while a reload runs in background.
class DetailsLoaded extends DetailsState {
  const DetailsLoaded(this.coin, {this.isRefreshing = false});

  final Coin coin;
  final bool isRefreshing;

  @override
  List<Object?> get props => [coin, isRefreshing];
}

/// Loading failed and there is nothing to show.
class DetailsError extends DetailsState {
  const DetailsError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
