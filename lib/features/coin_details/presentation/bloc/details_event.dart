// ============================================================================
// File    : details_event.dart
// Layer   : Presentation / Bloc
// Feature : Coin Details
// Purpose : Events handled by [DetailsBloc]. (part of details_bloc.dart)
// ============================================================================

part of 'details_bloc.dart';

/// Base class of all details events.
sealed class DetailsEvent extends Equatable {
  const DetailsEvent();

  @override
  List<Object?> get props => [];
}

/// Loads (or reloads) the coin details.
///
/// [completer] (optional) is completed when loading finishes so a
/// `RefreshIndicator` can await it.
class DetailsLoadRequested extends DetailsEvent {
  const DetailsLoadRequested({this.completer});
  final Completer<void>? completer;

  @override
  List<Object?> get props => [completer];
}
