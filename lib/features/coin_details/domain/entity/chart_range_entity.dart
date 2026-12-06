// ============================================================================
// File    : chart_range_entity.dart
// Layer   : Domain / Entity
// Feature : Coin Details
// Purpose : The chart ranges the user can pick, each mapped to the Binance
//           candle interval and candle count that draw it.
// ============================================================================

enum ChartRange {
  d1('1D', '15m', 96),
  d7('7D', '1h', 168),
  m1('1M', '4h', 180),
  y1('1Y', '1d', 365);

  const ChartRange(this.label, this.interval, this.limit);

  /// Text on the range tab.
  final String label;

  /// Binance kline interval.
  final String interval;

  /// Number of candles requested.
  final int limit;
}
