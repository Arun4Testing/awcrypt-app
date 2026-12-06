// ============================================================================
// File    : chart_point_model.dart
// Layer   : Data / Model
// Feature : Coin Details
// Purpose : Builds a chart point from one Binance kline row:
//           [openTime, open, high, low, close, volume, ...].
// ============================================================================

import '../../../../core/utils/parse.dart';
import '../../domain/entity/chart_point_entity.dart';

class ChartPointModel extends ChartPoint {
  const ChartPointModel(super.time, super.price);

  /// Returns null for malformed rows so one bad row never breaks the chart.
  static ChartPointModel? tryFromJson(dynamic e) {
    if (e is! List || e.length < 5) return null;
    final t = asInt(e[0]);
    final close = asDouble(e[4]);
    if (t == null || close == null) return null;
    return ChartPointModel(DateTime.fromMillisecondsSinceEpoch(t), close);
  }

  static List<ChartPointModel> listFromJson(dynamic list) => [
        for (final e in (list as List))
          if (tryFromJson(e) case final point?) point,
      ];
}
