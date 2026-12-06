import 'dart:math' as math;
import 'package:intl/intl.dart';

class Formatter {
  static const na = 'N/A';
  static final _grouped = NumberFormat('#,##0.00', 'en_US');
  static final _plain = NumberFormat('#,##0.##', 'en_US');

  /// 67432.1 -> $67,432.10 ; 0.00000012 -> $0.00000012 ; null -> N/A
  static String price(double? v) {
    if (v == null) return na;
    if (v == 0) return '\$0.00';
    final sign = v < 0 ? '-' : '';
    final a = v.abs();
    if (a >= 1) return '$sign\$${_grouped.format(a)}';
    final zeros = -(math.log(a) / math.ln10).floor() - 1;
    final decimals = math.min(zeros + 4, 18);
    var s = a.toStringAsFixed(decimals).replaceFirst(RegExp(r'0+$'), '');
    final dot = s.indexOf('.');
    final have = dot < 0 ? 0 : s.length - dot - 1;
    if (dot < 0) s = '$s.';
    if (have < 2) s = s.padRight(s.length + (2 - have), '0');
    return '$sign\$$s';
  }

  /// 1234567890 -> $1.23B ; 5600000 -> $5.60M ; 2.5e12 -> $2.50T
  static String compact(double? v, {bool currency = true}) {
    if (v == null) return na;
    final a = v.abs();
    final sign = v < 0 ? '-' : '';
    final p = currency ? '\$' : '';
    const units = <MapEntry<double, String>>[
      MapEntry(1e12, 'T'),
      MapEntry(1e9, 'B'),
      MapEntry(1e6, 'M'),
      MapEntry(1e3, 'K'),
    ];
    for (final u in units) {
      if (a >= u.key) {
        return '$sign$p${(a / u.key).toStringAsFixed(2)}${u.value}';
      }
    }
    return '$sign$p${currency ? _grouped.format(a) : _plain.format(a)}';
  }

  /// Supply values. [nullText] lets max supply show an infinity sign.
  static String supply(double? v, {String nullText = na}) =>
      v == null ? nullText : compact(v, currency: false);

  /// +2.10% / -3.46% / 0.00%
  static String percent(double? v) {
    if (v == null) return na;
    final r = (v * 100).round() / 100;
    if (r == 0) return '0.00%';
    return '${r > 0 ? '+' : ''}${r.toStringAsFixed(2)}%';
  }

  static bool isZeroChange(double? v) => v == null || (v * 100).round() == 0;
}
