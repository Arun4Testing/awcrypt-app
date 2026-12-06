class AppConstants {
  /// Public Binance market-data hosts (no API key needed). The first host is
  /// tried first; on a network error / geo-block the client fails over to the
  /// next one. `data-api.binance.vision` serves market data only.
  static const binanceHosts = <String>[
    'https://api.binance.com',
    'https://api1.binance.com',
    'https://api2.binance.com',
    'https://data-api.binance.vision',
  ];

  /// Only markets quoted in this asset are listed (BTCUSDT, ETHUSDT, ...).
  static const quoteAsset = 'USDT';

  static const timeout = Duration(seconds: 10);
  static const refreshInterval = Duration(seconds: 30);
  static const searchDebounce = Duration(milliseconds: 400);
  static const pageSize = 20;
  static const splashMinDuration = Duration(milliseconds: 1800);

  /// Binance returns every market in one response, so it is cached briefly.
  /// Normal loads (first load, search, sort, pagination) may use a copy up to
  /// [tickerCacheTtl] old; an explicit refresh accepts one up to [tickerMinGap] old.
  static const tickerCacheTtl = Duration(seconds: 60);
  static const tickerMinGap = Duration(seconds: 2);

  /// SharedPreferences key of the watchlist (list of Binance pair symbols).
  static const watchlistKey = 'watchlist_ids';
}
