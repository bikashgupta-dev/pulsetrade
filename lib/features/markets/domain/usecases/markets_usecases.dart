import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/markets/domain/repositories/markets_repository.dart';

class GetMarketsUseCase {
  const GetMarketsUseCase(this._repository);

  final MarketsRepository _repository;

  Future<Result<List<MarketPair>>> call() => _repository.getMarkets();
}

class WatchMarketsUseCase {
  const WatchMarketsUseCase(this._repository);

  final MarketsRepository _repository;

  Stream<Result<List<MarketPair>>> call() => _repository.watchMarkets();
}

class GetPriceSeriesUseCase {
  const GetPriceSeriesUseCase(this._repository);

  final MarketsRepository _repository;

  Future<Result<List<PricePoint>>> call({
    required String symbol,
    required MarketTimeframe timeframe,
  }) {
    return _repository.getPriceSeries(symbol: symbol, timeframe: timeframe);
  }
}

class WatchPriceSeriesUseCase {
  const WatchPriceSeriesUseCase(this._repository);

  final MarketsRepository _repository;

  Stream<Result<List<PricePoint>>> call({
    required String symbol,
    required MarketTimeframe timeframe,
  }) {
    return _repository.watchPriceSeries(symbol: symbol, timeframe: timeframe);
  }
}
