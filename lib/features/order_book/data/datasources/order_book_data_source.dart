import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/order_book/domain/entities/order_book_entities.dart';

/// Data source abstraction implemented by both [BinanceOrderBookDataSource]
/// and [SimulatedOrderBookDataSource].
abstract interface class OrderBookDataSource {
  Stream<Result<OrderBookSnapshot>> watchOrderBook(
    String symbol, {
    int depth = 15,
  });
}
