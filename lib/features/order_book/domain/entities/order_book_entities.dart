import 'package:equatable/equatable.dart';

/// Single price level inside an order book bid or ask ladder.
class OrderBookLevel extends Equatable {
  const OrderBookLevel({
    required this.price,
    required this.size,
    required this.total,
    required this.depthRatio,
  });

  final double price;
  final double size;
  final double total;
  final double depthRatio;

  @override
  List<Object?> get props => [price, size, total, depthRatio];
}

/// Real-time order book snapshot for a trading pair.
class OrderBookSnapshot extends Equatable {
  const OrderBookSnapshot({
    required this.symbol,
    required this.markPrice,
    required this.bids,
    required this.asks,
    required this.spread,
    required this.spreadPercent,
    required this.updatedAt,
  });

  final String symbol;
  final double markPrice;
  final List<OrderBookLevel> bids;
  final List<OrderBookLevel> asks;
  final double spread;
  final double spreadPercent;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
        symbol,
        markPrice,
        bids,
        asks,
        spread,
        spreadPercent,
        updatedAt,
      ];
}
