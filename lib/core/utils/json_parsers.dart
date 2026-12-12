/// Safe numeric and JSON field parsing helpers for exchange payloads.
abstract final class JsonParsers {
  /// Parses a dynamic JSON value ([num] or [String]) into a finite [double],
  /// returning [fallback] if null, non-numeric, NaN, or infinite.
  static double parseDouble(Object? value, {double fallback = 0.0}) {
    final parsed = tryParseDouble(value);
    return parsed ?? fallback;
  }

  /// Parses a dynamic JSON value into a finite [double], or returns `null`.
  static double? tryParseDouble(Object? value) {
    if (value == null) return null;
    if (value is num) {
      final result = value.toDouble();
      return result.isFinite ? result : null;
    }
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;
      final parsed = double.tryParse(trimmed);
      if (parsed == null || !parsed.isFinite) return null;
      return parsed;
    }
    return null;
  }

  /// Parses a dynamic JSON value ([int], [num], or [String]) into an [int].
  static int parseInt(Object? value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      return int.tryParse(value.trim()) ?? fallback;
    }
    return fallback;
  }
}
