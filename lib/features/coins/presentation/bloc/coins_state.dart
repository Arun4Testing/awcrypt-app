// ============================================================================
// File    : coins_state.dart
// Layer   : Presentation / Bloc
// Feature : Coins
// Purpose : All states emitted by [CoinsBloc]. Every state carries the active
//           [CoinsQuery] so the controls (search / sort / filter) stay in sync.
//           (part of coins_bloc.dart)
// ============================================================================

part of 'coins_bloc.dart';

/// Base class of all coins states.
sealed class CoinsState extends Equatable {
  const CoinsState(this.query);
  final CoinsQuery query;

  @override
  List<Object?> get props => [query];
}

/// Nothing requested yet.
class CoinsInitial extends CoinsState {
  const CoinsInitial(super.query);
}

/// Loading the first page (full-screen shimmer).
class CoinsLoading extends CoinsState {
  const CoinsLoading(super.query);
}

/// The first page failed to load.
class CoinsError extends CoinsState {
  const CoinsError(super.query, this.message);
  final String message;

  @override
  List<Object?> get props => [query, message];
}

/// Coins loaded successfully.
class CoinsLoaded extends CoinsState {
  const CoinsLoaded({
    required CoinsQuery query,
    required this.coins,
    required this.total,
    required this.hasMore,
    required this.updatedAt,
    this.stale = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  }) : super(query);

  final List<Coin> coins;
  final int total;
  final bool hasMore;

  /// Server answered from cache - live prices unavailable.
  final bool stale;

  /// A background refresh / re-query is running.
  final bool isRefreshing;

  /// The next page is being fetched.
  final bool isLoadingMore;

  /// The last "load more" request failed (show a Retry button).
  final bool loadMoreFailed;

  /// When this data was fetched.
  final DateTime updatedAt;

  CoinsLoaded copyWith({
    CoinsQuery? query,
    List<Coin>? coins,
    int? total,
    bool? hasMore,
    bool? isRefreshing,
    bool? isLoadingMore,
    bool? loadMoreFailed,
  }) =>
      CoinsLoaded(
        query: query ?? this.query,
        coins: coins ?? this.coins,
        total: total ?? this.total,
        hasMore: hasMore ?? this.hasMore,
        updatedAt: updatedAt,
        stale: stale,
        isRefreshing: isRefreshing ?? this.isRefreshing,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
      );

  @override
  List<Object?> get props => [
        query,
        coins,
        total,
        hasMore,
        stale,
        isRefreshing,
        isLoadingMore,
        loadMoreFailed,
        updatedAt,
      ];
}
