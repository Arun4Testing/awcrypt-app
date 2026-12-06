// ============================================================================
// File    : coin_entity.dart
// Layer   : Domain / Entity
// Feature : Coins
// Purpose : Pure business object describing a single cryptocurrency.
//           Contains no JSON / network logic - that lives in the data layer
//           (see data/model/coin_model.dart).
// ============================================================================

import 'package:equatable/equatable.dart';

/// A single cryptocurrency with its market information.
///
/// Nullable fields mean the backend did not provide that value.
class Coin extends Equatable {
  const Coin({
    required this.id,
    required this.symbol,
    required this.name,
    this.image,
    this.price,
    this.marketCap,
    this.volume24h,
    this.change24h,
    this.high24h,
    this.low24h,
    this.circulatingSupply,
    this.totalSupply,
    this.maxSupply,
    this.rank,
    this.isWatchlisted = false,
    this.description,
  });

  final String id;
  final String symbol;
  final String name;
  final String? image;
  final double? price;
  final double? marketCap;
  final double? volume24h;
  final double? change24h;
  final double? high24h;
  final double? low24h;
  final double? circulatingSupply;
  final double? totalSupply;
  final double? maxSupply;
  final int? rank;
  final bool isWatchlisted;
  final String? description;

  /// Returns a copy of this coin with the watchlist flag changed.
  Coin copyWith({bool? isWatchlisted}) => Coin(
        id: id,
        symbol: symbol,
        name: name,
        image: image,
        price: price,
        marketCap: marketCap,
        volume24h: volume24h,
        change24h: change24h,
        high24h: high24h,
        low24h: low24h,
        circulatingSupply: circulatingSupply,
        totalSupply: totalSupply,
        maxSupply: maxSupply,
        rank: rank,
        isWatchlisted: isWatchlisted ?? this.isWatchlisted,
        description: description,
      );

  @override
  List<Object?> get props => [
        id,
        symbol,
        name,
        image,
        price,
        marketCap,
        volume24h,
        change24h,
        high24h,
        low24h,
        circulatingSupply,
        totalSupply,
        maxSupply,
        rank,
        isWatchlisted,
        description,
      ];
}
