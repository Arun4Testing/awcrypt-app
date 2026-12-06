// ============================================================================
// File    : watchlist_bloc.dart
// Layer   : Presentation / Bloc
// Feature : Watchlist
// Purpose : Holds the user's watchlist for the whole app. Loads it from the
//           server and handles add / remove with an optimistic update that is
//           rolled back on failure.
//
//           Events -> watchlist_event.dart
//           States -> watchlist_state.dart
// ============================================================================

import 'dart:async';

import 'package:awcrypt/features/coins/domain/entity/coin_entity.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/messenger.dart';
import '../../domain/usecase/add_to_watchlist_usecase.dart';
import '../../domain/usecase/get_watchlist_ids_usecase.dart';
import '../../domain/usecase/get_watchlist_usecase.dart';
import '../../domain/usecase/remove_from_watchlist_usecase.dart';

part 'watchlist_event.dart';
part 'watchlist_state.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  WatchlistBloc(this._getWatchlist, this._getIds, this._add, this._remove)
      : super(const WatchlistInitial()) {
    on<WatchlistLoadRequested>(_onLoad);
    on<WatchlistToggled>(_onToggled);
  }

  final GetWatchlistUseCase _getWatchlist;
  final GetWatchlistIdsUseCase _getIds;
  final AddToWatchlistUseCase _add;
  final RemoveFromWatchlistUseCase _remove;

  Future<void> _onLoad(
    WatchlistLoadRequested event,
    Emitter<WatchlistState> emit,
  ) async {
    try {
      await _load(emit);
    } finally {
      if (!(event.completer?.isCompleted ?? true)) event.completer!.complete();
    }
  }

  Future<void> _load(Emitter<WatchlistState> emit) async {
    final prev = state;
    // The ids live in SharedPreferences, so they are known at once (even offline)
    // and every star is correct before any price has loaded.
    final stored = await _getIds();
    if (isClosed) return;
    final ids = {...stored, ...state.pending.where(state.ids.contains)};
    if (prev is WatchlistLoaded) {
      emit(WatchlistLoaded(
        coins: prev.coins,
        ids: ids,
        pending: prev.pending,
        isRefreshing: true,
      ));
    } else {
      emit(WatchlistLoading(ids: ids, pending: prev.pending));
    }
    try {
      final coins = await _getWatchlist();
      final latest = await _getIds();
      if (isClosed) return;
      emit(WatchlistLoaded(
        coins: coins,
        // keep ids of in-flight toggles so an optimistic star does not flicker
        ids: {
          ...latest,
          ...state.pending.where(state.ids.contains),
        },
        pending: state.pending,
      ));
    } on Failure catch (f) {
      if (isClosed) return;
      if (prev is WatchlistLoaded) {
        emit(WatchlistLoaded(
          coins: prev.coins,
          ids: state.ids,
          pending: state.pending,
        ));
        showSnack(f.message);
      } else {
        emit(WatchlistError(f.message, ids: state.ids, pending: state.pending));
      }
    }
  }

  /// Optimistic add / remove with rollback.
  Future<void> _onToggled(
    WatchlistToggled event,
    Emitter<WatchlistState> emit,
  ) async {
    final coin = event.coin;
    final id = coin.id;
    if (state.pending.contains(id)) return;
    final prev = state;
    final adding = !prev.ids.contains(id);
    final prevCoins = prev is WatchlistLoaded ? prev.coins : <Coin>[];

    final coins = adding
        ? [
            coin.copyWith(isWatchlisted: true),
            ...prevCoins.where((c) => c.id != id),
          ]
        : prevCoins.where((c) => c.id != id).toList();
    emit(WatchlistLoaded(
      coins: coins,
      ids: adding ? {...prev.ids, id} : ({...prev.ids}..remove(id)),
      pending: {...prev.pending, id},
    ));

    try {
      adding ? await _add(id) : await _remove(id);
      if (isClosed) return;
      final cur = state;
      emit(WatchlistLoaded(
        coins: cur is WatchlistLoaded ? cur.coins : coins,
        ids: cur.ids,
        pending: {...cur.pending}..remove(id),
      ));
      // We only had a partial list, so fetch the real one.
      if (prev is! WatchlistLoaded) add(const WatchlistLoadRequested());
    } on Failure catch (f) {
      if (isClosed) return;
      final cur = state;
      emit(WatchlistLoaded(
        coins: prevCoins,
        ids: adding ? ({...cur.ids}..remove(id)) : {...cur.ids, id},
        pending: {...cur.pending}..remove(id),
      ));
      showSnack(adding
          ? 'Could not add to watchlist. ${f.message}'
          : 'Could not remove from watchlist. ${f.message}');
    }
  }
}
