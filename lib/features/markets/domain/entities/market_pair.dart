import 'package:equatable/equatable.dart';

/// Supported chart and market summary timeframes.
enum MarketTimeframe {
  m1('1m'),
  m15('15m'),
  h1('1h'),
  d1('1d');

  const MarketTimeframe(this.label);
  final String label;
}

/// Filter tabs for the Markets list view.
enum MarketFilter {
  all('All'),
  topMovers('Top Movers'),
  watchlist('Watchlist');

  const MarketFilter(this.label);
  final String label;
}

/// Single price/candlestick sample on a chart series.
class PricePoint extends Equatable {
  const PricePoint({
    required this.index,
    required this.timestamp,
    required this.price,
    this.open,
    this.high,
    this.low,
    this.volume,
  });

  final int index;
  final DateTime timestamp;
  final double price;
  final double? open;
  final double? high;
  final double? low;
  final double? volume;

  PricePoint copyWith({
    int? index,
    DateTime? timestamp,
    double? price,
    double? open,
    double? high,
    double? low,
    double? volume,
  }) {
    return PricePoint(
      index: index ?? this.index,
      timestamp: timestamp ?? this.timestamp,
      price: price ?? this.price,
      open: open ?? this.open,
      high: high ?? this.high,
      low: low ?? this.low,
      volume: volume ?? this.volume,
    );
  }

  @override
  List<Object?> get props => [
        index,
        timestamp,
        price,
        open,
        high,
        low,
        volume,
      ];
}

/// Domain entity representing a tradable market pair and its live 24h snapshot.
class MarketPair extends Equatable {
  const MarketPair({
    required this.symbol,
    required this.baseAsset,
    required this.quoteAsset,
    required this.name,
    required this.price,
    required this.change24hPercent,
    required this.high24h,
    required this.low24h,
    required this.volume24hUsd,
    required this.sparkline,
  });

  /// Canonical hyphenated symbol used for routing (e.g. `BTC-USDT`).
  final String symbol;
  final String baseAsset;
  final String quoteAsset;
  final String name;
  final double price;
  final double change24hPercent;
  final double high24h;
  final double low24h;
  final double volume24hUsd;
  final List<double> sparkline;

  String get displayPair => '$baseAsset / $quoteAsset';
  String get compactSymbol => '$baseAsset$quoteAsset';
  bool get isBullish => change24hPercent >= 0;

  MarketPair copyWith({
    double? price,
    double? change24hPercent,
    double? high24h,
    double? low24h,
    double? volume24hUsd,
    List<double>? sparkline,
  }) {
    return MarketPair(
      symbol: symbol,
      baseAsset: baseAsset,
      quoteAsset: quoteAsset,
      name: name,
      price: price ?? this.price,
      change24hPercent: change24hPercent ?? this.change24hPercent,
      high24h: high24h ?? this.high24h,
      low24h: low24h ?? this.low24h,
      volume24hUsd: volume24hUsd ?? this.volume24hUsd,
      sparkline: sparkline ?? this.sparkline,
    );
  }

  @override
  List<Object?> get props => [
        symbol,
        baseAsset,
        quoteAsset,
        name,
        price,
        change24hPercent,
        high24h,
        low24h,
        volume24hUsd,
        sparkline,
      ];
}
