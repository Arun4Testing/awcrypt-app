// ============================================================================
// File    : coin_details_repository_impl.dart
// Layer   : Data / Repository (implementation)
// Feature : Coin Details
// Purpose : Implements the domain [CoinDetailsRepository] contract by
//           delegating to the remote datasource.
// ============================================================================

import 'package:awcrypt/features/coins/domain/entity/coin_entity.dart';

import '../../domain/entity/chart_point_entity.dart';
import '../../domain/entity/chart_range_entity.dart';
import '../../domain/repository/coin_details_repository.dart';
import '../datasource/coin_details_remote_datasource.dart';

/// Default [CoinDetailsRepository] implementation.
class CoinDetailsRepositoryImpl implements CoinDetailsRepository {
  const CoinDetailsRepositoryImpl(this._remote);

  final CoinDetailsRemoteDataSource _remote;

  @override
  Future<Coin> getCoin(String id) => _remote.getCoin(id);

  @override
  Future<List<ChartPoint>> getChart(String id, ChartRange range) =>
      _remote.getChart(id, range);
}
