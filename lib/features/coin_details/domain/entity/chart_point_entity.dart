// ============================================================================
// File    : chart_point_entity.dart
// Layer   : Domain / Entity
// Feature : Coin Details
// Purpose : One (time, price) sample of the price chart.
// ============================================================================

import 'package:equatable/equatable.dart';

/// A single price sample on the chart.
class ChartPoint extends Equatable {
  const ChartPoint(this.time, this.price);

  final DateTime time;
  final double price;

  @override
  List<Object?> get props => [time, price];
}
