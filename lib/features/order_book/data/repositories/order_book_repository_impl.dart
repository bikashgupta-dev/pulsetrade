import 'package:pulsetrade/core/error/app_failure.dart';
import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/order_book/data/datasources/simulated_order_book_data_source.dart';
import 'package:pulsetrade/features/order_book/domain/entities/order_book_entities.dart';
import 'package:pulsetrade/features/order_book/domain/repositories/order_book_repository.dart';

class OrderBookRepositoryImpl implements OrderBookRepository {
  const OrderBookRepositoryImpl(this._dataSource);

  final SimulatedOrderBookDataSource _dataSource;

  @override
  Stream<Result<OrderBookSnapshot>> watchOrderBook(String symbol) async* {
    try {
      await for (final snapshot in _dataSource.watchOrderBook(symbol)) {
        yield Success(snapshot);
      }
    } on StateError catch (e) {
      yield FailureResult(NotFoundFailure(message: e.message, cause: e));
    } catch (e) {
      yield FailureResult(
        NetworkFailure(
          message: 'Order book stream interrupted for $symbol.',
          cause: e,
        ),
      );
    }
  }
}
