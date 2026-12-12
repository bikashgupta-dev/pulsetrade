import 'package:equatable/equatable.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/order_book/domain/entities/order_book_entities.dart';

enum OrderBookStatus { initial, loading, loaded, error }

class OrderBookState extends Equatable {
  const OrderBookState({
    this.status = OrderBookStatus.initial,
    this.selectedSymbol = 'BTC-USDT',
    this.timeframe = MarketTimeframe.h1,
    this.priceSeries = const [],
    this.snapshot,
    this.errorMessage,
  });

  final OrderBookStatus status;
  final String selectedSymbol;
  final MarketTimeframe timeframe;
  final List<PricePoint> priceSeries;
  final OrderBookSnapshot? snapshot;
  final String? errorMessage;

  OrderBookState copyWith({
    OrderBookStatus? status,
    String? selectedSymbol,
    MarketTimeframe? timeframe,
    List<PricePoint>? priceSeries,
    OrderBookSnapshot? snapshot,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OrderBookState(
      status: status ?? this.status,
      selectedSymbol: selectedSymbol ?? this.selectedSymbol,
      timeframe: timeframe ?? this.timeframe,
      priceSeries: priceSeries ?? this.priceSeries,
      snapshot: snapshot ?? this.snapshot,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        selectedSymbol,
        timeframe,
        priceSeries,
        snapshot,
        errorMessage,
      ];
}
