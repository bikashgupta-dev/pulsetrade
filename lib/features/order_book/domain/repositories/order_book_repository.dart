import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/order_book/domain/entities/order_book_entities.dart';

/// Contract for streaming real-time order book depth snapshots.
abstract interface class OrderBookRepository {
  Stream<Result<OrderBookSnapshot>> watchOrderBook(String symbol);
}
