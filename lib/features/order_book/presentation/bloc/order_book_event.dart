import 'package:equatable/equatable.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';

sealed class OrderBookEvent extends Equatable {
  const OrderBookEvent();

  @override
  List<Object?> get props => [];
}

final class OrderBookPairSelected extends OrderBookEvent {
  const OrderBookPairSelected(this.symbol);

  final String symbol;

  @override
  List<Object?> get props => [symbol];
}

final class OrderBookTimeframeSelected extends OrderBookEvent {
  const OrderBookTimeframeSelected(this.timeframe);

  final MarketTimeframe timeframe;

  @override
  List<Object?> get props => [timeframe];
}

final class OrderBookDepthRequested extends OrderBookEvent {
  const OrderBookDepthRequested(this.symbol);

  final String symbol;

  @override
  List<Object?> get props => [symbol];
}

final class OrderBookSeriesRequested extends OrderBookEvent {
  const OrderBookSeriesRequested({
    required this.symbol,
    required this.timeframe,
  });

  final String symbol;
  final MarketTimeframe timeframe;

  @override
  List<Object?> get props => [symbol, timeframe];
}
