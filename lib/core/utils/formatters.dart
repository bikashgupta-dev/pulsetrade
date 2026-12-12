/// Numeric, currency, percentage, and compact quantity formatting utilities.
abstract final class Formatters {
  /// Formats a numeric value as a currency string with adaptive precision.
  static String currency(
    double value, {
    int? decimals,
    String symbol = r'$',
  }) {
    final resolvedDecimals = decimals ?? _adaptivePriceDecimals(value);
    final sign = value < 0 ? '-' : '';
    final formatted = _formatWithThousands(value.abs(), resolvedDecimals);
    return '$sign$symbol$formatted';
  }

  /// Formats an order-book or quote price without a currency prefix.
  static String price(double value, {int? decimals}) {
    final resolvedDecimals = decimals ?? _adaptivePriceDecimals(value);
    return _formatWithThousands(value, resolvedDecimals);
  }

  /// Formats a percentage change such as `+3.42%` or `-1.18%`.
  static String percentage(
    double value, {
    bool includeSign = true,
    int decimals = 2,
  }) {
    final sign = !includeSign
        ? ''
        : value > 0
            ? '+'
            : value < 0
                ? '-'
                : '';
    return '$sign${value.abs().toStringAsFixed(decimals)}%';
  }

  /// Formats large volumes/market caps using `K`, `M`, `B`, `T` suffixes.
  static String compactNumber(
    double value, {
    String prefix = '',
    int decimals = 2,
  }) {
    final abs = value.abs();
    final sign = value < 0 ? '-' : '';

    if (abs >= 1e12) {
      return '$sign$prefix${(abs / 1e12).toStringAsFixed(decimals)}T';
    }
    if (abs >= 1e9) {
      return '$sign$prefix${(abs / 1e9).toStringAsFixed(decimals)}B';
    }
    if (abs >= 1e6) {
      return '$sign$prefix${(abs / 1e6).toStringAsFixed(decimals)}M';
    }
    if (abs >= 1e3) {
      return '$sign$prefix${(abs / 1e3).toStringAsFixed(decimals)}K';
    }
    return '$sign$prefix${abs.toStringAsFixed(decimals)}';
  }

  /// Formats base asset order sizes cleanly for order book rows.
  static String quantity(double value) {
    if (value >= 1000) return value.toStringAsFixed(1);
    if (value >= 10) return value.toStringAsFixed(2);
    if (value >= 1) return value.toStringAsFixed(3);
    return value.toStringAsFixed(4);
  }

  static int _adaptivePriceDecimals(double value) {
    final abs = value.abs();
    if (abs >= 1000) return 2;
    if (abs >= 10) return 2;
    if (abs >= 1) return 3;
    if (abs >= 0.01) return 4;
    return 6;
  }

  static String _formatWithThousands(double value, int decimals) {
    final fixed = value.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final integerPart = parts[0];
    final buffer = StringBuffer();

    for (var i = 0; i < integerPart.length; i++) {
      final remaining = integerPart.length - i;
      buffer.write(integerPart[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write(',');
      }
    }

    if (parts.length == 1) return buffer.toString();
    return '$buffer.${parts[1]}';
  }
}
