import 'package:pulsetrade/core/error/app_failure.dart';
import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/markets/data/datasources/simulated_market_data_source.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/markets/domain/repositories/markets_repository.dart';

class MarketsRepositoryImpl implements MarketsRepository {
  const MarketsRepositoryImpl(this._dataSource);

  final SimulatedMarketDataSource _dataSource;

  @override
  Future<Result<List<MarketPair>>> getMarkets() async {
    try {
      return Success(_dataSource.currentMarkets);
    } catch (e) {
      return FailureResult(
        UnexpectedFailure(
          message: 'Failed to load market pairs.',
          cause: e,
        ),
      );
    }
  }

  @override
  Stream<Result<List<MarketPair>>> watchMarkets() async* {
    try {
      await for (final markets in _dataSource.watchMarkets()) {
        yield Success(markets);
      }
    } catch (e) {
      yield FailureResult(
        NetworkFailure(
          message: 'Live market stream interrupted.',
          cause: e,
        ),
      );
    }
  }

  @override
  Future<Result<List<PricePoint>>> getPriceSeries({
    required String symbol,
    required MarketTimeframe timeframe,
  }) async {
    try {
      final series = _dataSource.getPriceSeries(
        symbol: symbol,
        timeframe: timeframe,
      );
      return Success(series);
    } on StateError catch (e) {
      return FailureResult(
        NotFoundFailure(message: e.message, cause: e),
      );
    } catch (e) {
      return FailureResult(
        UnexpectedFailure(
          message: 'Failed to load price series for $symbol.',
          cause: e,
        ),
      );
    }
  }
}
