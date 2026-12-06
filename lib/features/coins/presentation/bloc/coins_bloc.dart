// ============================================================================
// File    : coins_bloc.dart
// Layer   : Presentation / Bloc
// Feature : Coins
// Purpose : Business-logic component for the coin list screen. Handles first
//           load, pull-to-refresh, search (debounced), sort, filter and
//           infinite-scroll pagination.
//
//           Events -> coins_event.dart
//           States -> coins_state.dart
// ============================================================================

import 'dart:async';
import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/utils/debouncer.dart';
import '../../../../core/utils/messenger.dart';
import '../../domain/entity/coin_entity.dart';
import '../../domain/entity/coins_query_entity.dart';
import '../../domain/usecase/get_coins_usecase.dart';

part 'coins_event.dart';
part 'coins_state.dart';

class CoinsBloc extends Bloc<CoinsEvent, CoinsState> {
  CoinsBloc(this._getCoins) : super(const CoinsInitial(CoinsQuery())) {
    on<CoinsLoadRequested>(
      (event, emit) => _fetchFirst(emit, showLoading: true),
    );
    on<CoinsRefreshRequested>(_onRefresh);
    on<CoinsRefreshIfStaleRequested>(_onRefreshIfStale);
    on<CoinsSearchChanged>(_onSearchChanged);
    on<CoinsSortChanged>(
      (event, emit) => _apply(emit, state.query.copyWith(sort: event.sort)),
    );
    on<CoinsOrderToggled>(
      (event, emit) => _apply(
        emit,
        state.query.copyWith(
          order: state.query.order == 'desc' ? 'asc' : 'desc',
        ),
      ),
    );
    on<CoinsFilterChanged>(
      (event, emit) => _apply(emit, state.query.copyWith(filter: event.filter)),
    );
    on<CoinsFiltersCleared>(_onFiltersCleared);
    on<_CoinsQueryApplied>((event, emit) => _apply(emit, event.query));
    on<CoinsLoadMoreRequested>(_onLoadMore);
  }

  final GetCoinsUseCase _getCoins;
  final _debouncer = Debouncer(AppConstants.searchDebounce);

  /// Id of the latest request; responses from older requests are ignored.
  int _req = 0;

  // --------------------------------------------------------------------------
  // Event handlers
  // --------------------------------------------------------------------------

  Future<void> _onRefresh(
    CoinsRefreshRequested event,
    Emitter<CoinsState> emit,
  ) async {
    try {
      await _fetchFirst(emit, showLoading: false, refresh: true);
    } finally {
      if (!(event.completer?.isCompleted ?? true)) event.completer!.complete();
    }
  }

  Future<void> _onRefreshIfStale(
    CoinsRefreshIfStaleRequested event,
    Emitter<CoinsState> emit,
  ) async {
    final s = state;
    if (s is CoinsLoaded &&
        DateTime.now().difference(s.updatedAt) < AppConstants.refreshInterval) {
      return;
    }
    await _fetchFirst(emit, showLoading: false, refresh: true);
  }

  /// Debounces typing, then re-queries through [_CoinsQueryApplied].
  void _onSearchChanged(CoinsSearchChanged event, Emitter<CoinsState> emit) {
    _debouncer.run(() {
      if (isClosed) return;
      add(_CoinsQueryApplied(state.query.copyWith(search: event.text.trim())));
    });
  }

  Future<void> _onFiltersCleared(
    CoinsFiltersCleared event,
    Emitter<CoinsState> emit,
  ) async {
    _debouncer.cancel();
    await _apply(emit, const CoinsQuery());
  }

  Future<void> _onLoadMore(
    CoinsLoadMoreRequested event,
    Emitter<CoinsState> emit,
  ) async {
    final s = state;
    if (s is! CoinsLoaded || s.isLoadingMore || s.isRefreshing || !s.hasMore) {
      return;
    }
    if (s.loadMoreFailed && !event.retry) return;

    final req = _req;
    emit(s.copyWith(isLoadingMore: true, loadMoreFailed: false));
    try {
      final next = s.coins.length ~/ AppConstants.pageSize + 1;
      final res = await _getCoins(GetCoinsParams(
        page: next,
        limit: AppConstants.pageSize,
        query: s.query,
      ));
      if (isClosed || req != _req) return;
      final seen = s.coins.map((c) => c.id).toSet();
      emit(s.copyWith(
        coins: [...s.coins, ...res.coins.where((c) => !seen.contains(c.id))],
        hasMore: res.hasMore,
        total: res.total,
        isLoadingMore: false,
      ));
    } on Failure {
      if (isClosed || req != _req) return;
      emit(s.copyWith(isLoadingMore: false, loadMoreFailed: true));
    }
  }

  // --------------------------------------------------------------------------
  // Helpers
  // --------------------------------------------------------------------------

  /// Applies a new query (search / sort / filter) unless it is unchanged.
  Future<void> _apply(Emitter<CoinsState> emit, CoinsQuery q) async {
    if (isClosed || q == state.query) return;
    await _fetchFirst(emit, showLoading: false, newQuery: q);
  }

  /// Loads page 1 for the current (or [newQuery]) query.
  Future<void> _fetchFirst(
    Emitter<CoinsState> emit, {
    required bool showLoading,
    CoinsQuery? newQuery,
    bool refresh = false,
  }) async {
    final prev = state;
    final query = newQuery ?? prev.query;
    final req = ++_req;

    if (prev is CoinsLoaded && !showLoading) {
      emit(prev.copyWith(
        query: query,
        isRefreshing: true,
        isLoadingMore: false,
        loadMoreFailed: false,
      ));
    } else {
      emit(CoinsLoading(query));
    }

    // On plain refresh keep the same number of rows so the list does not jump.
    final keepRows = prev is CoinsLoaded && !showLoading && newQuery == null;
    final limit = keepRows
        ? math.min(
            math.max((prev).coins.length, AppConstants.pageSize),
            100,
          )
        : AppConstants.pageSize;

    try {
      final page = await _getCoins(
        GetCoinsParams(page: 1, limit: limit, query: query, refresh: refresh),
      );
      if (isClosed || req != _req) return;
      emit(CoinsLoaded(
        query: query,
        coins: page.coins,
        total: page.total,
        hasMore: page.hasMore,
        stale: page.stale,
        updatedAt: DateTime.now(),
      ));
    } on Failure catch (f) {
      if (isClosed || req != _req) return;
      if (keepRows) {
        emit((prev).copyWith(isRefreshing: false));
        showSnack(f.message);
      } else {
        emit(CoinsError(query, f.message));
      }
    }
  }

  @override
  Future<void> close() {
    _debouncer.cancel();
    return super.close();
  }
}
