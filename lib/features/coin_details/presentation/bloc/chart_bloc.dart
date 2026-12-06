// ============================================================================
// File    : chart_bloc.dart
// Layer   : Presentation / Bloc
// Feature : Coin Details
// Purpose : Loads the price chart of a coin and switches between ranges
//           (1D / 7D / 1M / 1Y). Only the latest request wins, so rapid range
//           switching never shows stale data.
//
//           Events -> chart_event.dart
//           States -> chart_state.dart
// ============================================================================

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entity/chart_point_entity.dart';
import '../../domain/entity/chart_range_entity.dart';
import '../../domain/usecase/get_coin_chart_usecase.dart';

part 'chart_event.dart';
part 'chart_state.dart';

class ChartBloc extends Bloc<ChartEvent, ChartState> {
  ChartBloc(this._getChart, this.id)
      : super(const ChartInitial(ChartRange.d1)) {
    on<ChartLoadRequested>(_onLoad);
    on<ChartRangeChanged>((event, emit) => _load(emit, event.range));
  }

  final GetCoinChartUseCase _getChart;

  /// Id of the coin whose chart is shown.
  final String id;

  /// Id of the latest request; responses from older requests are ignored.
  int _req = 0;

  Future<void> _onLoad(
    ChartLoadRequested event,
    Emitter<ChartState> emit,
  ) async {
    try {
      await _load(emit, state.range);
    } finally {
      if (!(event.completer?.isCompleted ?? true)) event.completer!.complete();
    }
  }

  Future<void> _load(Emitter<ChartState> emit, ChartRange range) async {
    final req = ++_req;
    final cur = state;
    final prev = cur is ChartLoaded
        ? cur.points
        : (cur is ChartLoading ? cur.previous : null);
    emit(ChartLoading(range, previous: prev));
    try {
      final pts = await _getChart(GetCoinChartParams(id: id, range: range));
      if (isClosed || req != _req) return;
      emit(ChartLoaded(range, pts));
    } on Failure catch (f) {
      if (isClosed || req != _req) return;
      emit(ChartError(range, f.message));
    }
  }
}
