// ============================================================================
// File    : coin_model.dart
// Layer   : Data / Model
// Feature : Coins
// Purpose : JSON-aware version of the [Coin] entity. Builds itself from one
//           element of Binance's `/api/v3/ticker/24hr` response.
//
//           Binance only provides price / volume / 24h statistics. Market cap,
//           supply, rank, logo and description stay null (shown as N/A) until a
//           market-cap data source is added.
// ============================================================================

import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/parse.dart';
import '../../domain/entity/coin_entity.dart';

/// Binance has no coin-name endpoint, so common coins get a display name.
/// Anything not listed shows its ticker (e.g. "ARB").
const _names = <String, String>{
  'BTC': 'Bitcoin',
  'ETH': 'Ethereum',
  'BNB': 'BNB',
  'SOL': 'Solana',
  'XRP': 'XRP',
  'ADA': 'Cardano',
  'DOGE': 'Dogecoin',
  'TRX': 'TRON',
  'AVAX': 'Avalanche',
  'LINK': 'Chainlink',
  'DOT': 'Polkadot',
  'POL': 'Polygon',
  'MATIC': 'Polygon',
  'LTC': 'Litecoin',
  'BCH': 'Bitcoin Cash',
  'SHIB': 'Shiba Inu',
  'TON': 'Toncoin',
  'UNI': 'Uniswap',
  'ATOM': 'Cosmos',
  'XLM': 'Stellar',
  'ETC': 'Ethereum Classic',
  'NEAR': 'NEAR Protocol',
  'APT': 'Aptos',
  'ARB': 'Arbitrum',
  'OP': 'Optimism',
  'FIL': 'Filecoin',
  'INJ': 'Injective',
  'SUI': 'Sui',
  'AAVE': 'Aave',
  'PEPE': 'Pepe',
  'HBAR': 'Hedera',
  'ICP': 'Internet Computer',
  'ALGO': 'Algorand',
  'VET': 'VeChain',
  'RUNE': 'THORChain',
  'SAND': 'The Sandbox',
  'MANA': 'Decentraland',
  'CRV': 'Curve DAO',
  'MKR': 'Maker',
  'EOS': 'EOS',
  'XMR': 'Monero',
  'WLD': 'Worldcoin',
  'SEI': 'Sei',
  'TIA': 'Celestia',
  'JUP': 'Jupiter',
  'ENA': 'Ethena',
  'USDC': 'USD Coin',
};

/// Data-layer representation of a [Coin] parsed from Binance JSON.
class CoinModel extends Coin {
  const CoinModel({
    required super.id,
    required super.symbol,
    required super.name,
    super.image,
    super.price,
    super.marketCap,
    super.volume24h,
    super.change24h,
    super.high24h,
    super.low24h,
    super.circulatingSupply,
    super.totalSupply,
    super.maxSupply,
    super.rank,
    super.isWatchlisted,
    super.description,
  });

  /// Builds a [CoinModel] from one 24h ticker object, e.g.
  /// `{"symbol":"BTCUSDT","priceChangePercent":"2.10","lastPrice":"67432.10",
  ///   "highPrice":"...","lowPrice":"...","quoteVolume":"..."}`.
  ///
  /// Returns null for markets that are not quoted in USDT or have no price /
  /// no trading volume (halted markets).
  static CoinModel? tryFromTicker(Map<String, dynamic> j) {
    const quote = AppConstants.quoteAsset;
    final pair = asString(j['symbol']);
    if (pair.length <= quote.length || !pair.endsWith(quote)) return null;
    final base = pair.substring(0, pair.length - quote.length);

    final price = asDouble(j['lastPrice']);
    final volume = asDouble(j['quoteVolume']);
    if (price == null || price <= 0 || volume == null || volume <= 0) {
      return null;
    }

    return CoinModel(
      id: pair,
      symbol: base,
      name: _names[base] ?? base,
      price: price,
      change24h: asDouble(j['priceChangePercent']),
      high24h: asDouble(j['highPrice']),
      low24h: asDouble(j['lowPrice']),
      volume24h: volume,
    );
  }

  /// Builds a coin from a single-symbol ticker response (coin details).
  factory CoinModel.fromTicker(Map<String, dynamic> j) {
    final c = tryFromTicker(j);
    if (c == null) throw const FormatException('Not a tradable USDT market');
    return c;
  }

  /// Parses the full `/ticker/24hr` array, skipping unusable markets.
  static List<CoinModel> listFromTickers(dynamic list) => [
        for (final e in (list as List))
          if (e is Map)
            if (tryFromTicker(Map<String, dynamic>.from(e)) case final c?) c,
      ];
}
