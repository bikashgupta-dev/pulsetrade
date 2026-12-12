/// Metadata and symbol translation helpers for Binance Spot symbols.
abstract final class BinanceSymbolMapper {
  static const List<String> defaultExchangeSymbols = [
    'BTCUSDT',
    'ETHUSDT',
    'SOLUSDT',
    'BNBUSDT',
    'XRPUSDT',
    'ADAUSDT',
  ];

  static const Map<String, ({String base, String quote, String name})>
      _knownAssets = {
    'BTCUSDT': (base: 'BTC', quote: 'USDT', name: 'Bitcoin'),
    'ETHUSDT': (base: 'ETH', quote: 'USDT', name: 'Ethereum'),
    'SOLUSDT': (base: 'SOL', quote: 'USDT', name: 'Solana'),
    'BNBUSDT': (base: 'BNB', quote: 'USDT', name: 'BNB'),
    'XRPUSDT': (base: 'XRP', quote: 'USDT', name: 'XRP'),
    'ADAUSDT': (base: 'ADA', quote: 'USDT', name: 'Cardano'),
  };

  /// Converts a canonical symbol (e.g. `BTC-USDT`) to Binance format (`BTCUSDT`).
  static String toExchangeSymbol(String canonicalSymbol) {
    return canonicalSymbol
        .trim()
        .toUpperCase()
        .replaceAll('-', '')
        .replaceAll('/', '');
  }

  /// Converts a Binance symbol (`BTCUSDT`) to canonical format (`BTC-USDT`).
  static String toCanonicalSymbol(String exchangeSymbol) {
    final parts = splitSymbol(exchangeSymbol);
    return '${parts.base}-${parts.quote}';
  }

  /// Splits an exchange or canonical symbol into base, quote, and display name.
  static ({String base, String quote, String name}) splitSymbol(
    String rawSymbol,
  ) {
    final normalized = toExchangeSymbol(rawSymbol);
    final known = _knownAssets[normalized];
    if (known != null) return known;

    const knownQuotes = ['USDT', 'USDC', 'FDUSD', 'BUSD', 'BTC', 'ETH'];
    for (final quote in knownQuotes) {
      if (normalized.endsWith(quote) && normalized.length > quote.length) {
        final base = normalized.substring(0, normalized.length - quote.length);
        return (base: base, quote: quote, name: base);
      }
    }

    return (base: normalized, quote: 'USDT', name: normalized);
  }
}
