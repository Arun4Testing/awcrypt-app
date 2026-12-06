double? asDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.isFinite ? v.toDouble() : null;
  if (v is String) {
    final d = double.tryParse(v.trim());
    return (d != null && d.isFinite) ? d : null;
  }
  return null;
}

int? asInt(dynamic v) => asDouble(v)?.round();

String asString(dynamic v, [String fallback = '']) =>
    v == null ? fallback : v.toString();
