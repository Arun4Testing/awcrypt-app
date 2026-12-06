// ============================================================================
// File    : market_stats_bloc.dart
// Layer   : Presentation / Bloc
// Feature : Market Stats
// Purpose : Loads the global market statistics. A reload keeps the previous
//           data on screen (with a refresh bar) and shows a snackbar if the
//           reload fails.
//
//           Events -> market_stats_event.dart
//           States -> market_stats_state.dart
// ============================================================================

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/messenger.dart';
import '../../domain/entity/market_stats_entity.dart';
import '../../domain/usecase/get_market_stats_usecase.dart';

part 'market_stats_event.dart';
part 'market_stats_state.dart';

class MarketStatsBloc extends Bloc<MarketStatsEvent, MarketState> {
  MarketStatsBloc(this._getStats) : super(const MarketInitial()) {
    on<MarketStatsLoadRequested>(_onLoad);
  }

  final GetMarketStatsUseCase _getStats;

  Future<void> _onLoad(
    MarketStatsLoadRequested event,
    Emitter<MarketState> emit,
  ) async {
    try {
      final prev = state;
      if (prev is MarketLoaded) {
        emit(MarketLoaded(prev.stats, isRefreshing: true));
      } else {
        emit(const MarketLoading());
      }
      try {
        final stats = await _getStats(refresh: event.refresh);
        if (isClosed) return;
        emit(MarketLoaded(stats));
      } on Failure catch (f) {
        if (isClosed) return;
        if (prev is MarketLoaded) {
          // Keep showing the old data and just tell the user the reload failed.
          emit(MarketLoaded(prev.stats));
          showSnack(f.message);
        } else {
          emit(MarketError(f.message));
        }
      }
    } finally {
      if (!(event.completer?.isCompleted ?? true)) event.completer!.complete();
    }
  }
}
