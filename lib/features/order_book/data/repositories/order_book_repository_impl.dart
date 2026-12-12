import 'package:pulsetrade/core/error/app_failure.dart';
import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/order_book/data/datasources/order_book_data_source.dart';
import 'package:pulsetrade/features/order_book/domain/entities/order_book_entities.dart';
import 'package:pulsetrade/features/order_book/domain/repositories/order_book_repository.dart';

class OrderBookRepositoryImpl implements OrderBookRepository {
  const OrderBookRepositoryImpl(this._dataSource);

  final OrderBookDataSource _dataSource;

  @override
  Stream<Result<OrderBookSnapshot>> watchOrderBook(String symbol) async* {
    try {
      yield* _dataSource.watchOrderBook(symbol);
    } catch (e) {
      yield FailureResult<OrderBookSnapshot>(
        NetworkFailure(
          message: 'Order book stream interrupted for $symbol.',
          cause: e,
        ),
      );
    }
  }
}
