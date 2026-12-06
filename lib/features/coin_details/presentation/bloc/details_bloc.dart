// ============================================================================
// File    : details_bloc.dart
// Layer   : Presentation / Bloc
// Feature : Coin Details
// Purpose : Loads the details of a single coin. If an [initial] coin is passed
//           (e.g. from the list) it is shown immediately and refreshed in the
//           background.
//
//           Events -> details_event.dart
//           States -> details_state.dart
// ============================================================================

import 'dart:async';

import 'package:awcrypt/features/coins/domain/entity/coin_entity.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/messenger.dart';
import '../../domain/usecase/get_coin_details_usecase.dart';

part 'details_event.dart';
part 'details_state.dart';

class DetailsBloc extends Bloc<DetailsEvent, DetailsState> {
  DetailsBloc(this._getCoin, this.id, {Coin? initial})
      : super(
            initial == null ? const DetailsInitial() : DetailsLoaded(initial)) {
    on<DetailsLoadRequested>(_onLoad);
  }

  final GetCoinDetailsUseCase _getCoin;

  /// Id of the coin being shown.
  final String id;

  Future<void> _onLoad(
    DetailsLoadRequested event,
    Emitter<DetailsState> emit,
  ) async {
    try {
      final prev = state;
      if (prev is DetailsLoaded) {
        emit(DetailsLoaded(prev.coin, isRefreshing: true));
      } else {
        emit(const DetailsLoading());
      }
      try {
        final coin = await _getCoin.call(id);
        if (isClosed) return;
        emit(DetailsLoaded(coin));
      } on Failure catch (f) {
        if (isClosed) return;
        if (prev is DetailsLoaded) {
          // Keep showing the old data and just tell the user the refresh failed.
          emit(DetailsLoaded(prev.coin));
          showSnack(f.message);
        } else {
          emit(DetailsError(f.message));
        }
      }
    } finally {
      if (!(event.completer?.isCompleted ?? true)) event.completer!.complete();
    }
  }
}
