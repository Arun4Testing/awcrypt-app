// ============================================================================
// File    : get_coin_details_usecase.dart
// Layer   : Domain / UseCase
// Feature : Coin Details
// Purpose : Business action - "get the full details of one coin".
// ============================================================================

import 'package:awcrypt/features/coins/domain/entity/coin_entity.dart';

import '../repository/coin_details_repository.dart';

/// Loads one coin by id through [CoinDetailsRepository].
class GetCoinDetailsUseCase {
  const GetCoinDetailsUseCase(this._repository);

  final CoinDetailsRepository _repository;

  Future<Coin> call(String id) => _repository.getCoin(id);
}
