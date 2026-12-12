import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/order_book/domain/entities/order_book_entities.dart';
import 'package:pulsetrade/features/order_book/domain/repositories/order_book_repository.dart';

class WatchOrderBookUseCase {
  const WatchOrderBookUseCase(this._repository);

  final OrderBookRepository _repository;

  Stream<Result<OrderBookSnapshot>> call(String symbol) {
    return _repository.watchOrderBook(symbol);
  }
}
