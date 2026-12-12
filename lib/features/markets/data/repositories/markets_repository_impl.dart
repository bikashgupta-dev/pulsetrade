import 'package:pulsetrade/core/error/app_failure.dart';
import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/markets/data/datasources/markets_data_source.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/markets/domain/repositories/markets_repository.dart';

class MarketsRepositoryImpl implements MarketsRepository {
  const MarketsRepositoryImpl(this._dataSource);

  final MarketsDataSource _dataSource;

  @override
  Future<Result<List<MarketPair>>> getMarkets() async {
    try {
      return await _dataSource.fetchMarkets();
    } catch (e) {
      return FailureResult<List<MarketPair>>(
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
      yield* _dataSource.watchMarkets();
    } catch (e) {
      yield FailureResult<List<MarketPair>>(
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
      return await _dataSource.fetchPriceSeries(
        symbol: symbol,
        timeframe: timeframe,
      );
    } catch (e) {
      return FailureResult<List<PricePoint>>(
        UnexpectedFailure(
          message: 'Failed to load price series for $symbol.',
          cause: e,
        ),
      );
    }
  }

  @override
  Stream<Result<List<PricePoint>>> watchPriceSeries({
    required String symbol,
    required MarketTimeframe timeframe,
  }) async* {
    try {
      yield* _dataSource.watchPriceSeries(
        symbol: symbol,
        timeframe: timeframe,
      );
    } catch (e) {
      yield FailureResult<List<PricePoint>>(
        NetworkFailure(
          message: 'Price series stream interrupted for $symbol.',
          cause: e,
        ),
      );
    }
  }
}
