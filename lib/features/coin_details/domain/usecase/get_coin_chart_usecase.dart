// ============================================================================
// File    : get_coin_chart_usecase.dart
// Layer   : Domain / UseCase
// Feature : Coin Details
// Purpose : Business action - "get the price history of a coin for a range".
// ============================================================================

import 'package:equatable/equatable.dart';

import '../entity/chart_point_entity.dart';
import '../entity/chart_range_entity.dart';
import '../repository/coin_details_repository.dart';

/// Input parameters for [GetCoinChartUseCase].
class GetCoinChartParams extends Equatable {
  const GetCoinChartParams({required this.id, required this.range});

  final String id;
  final ChartRange range;

  @override
  List<Object?> get props => [id, range];
}

/// Loads chart points through [CoinDetailsRepository].
class GetCoinChartUseCase {
  const GetCoinChartUseCase(this._repository);

  final CoinDetailsRepository _repository;

  Future<List<ChartPoint>> call(GetCoinChartParams params) =>
      _repository.getChart(params.id, params.range);
}
