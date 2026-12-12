import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';

/// Contract for fetching and streaming live market tickers and chart series.
abstract interface class MarketsRepository {
  Future<Result<List<MarketPair>>> getMarkets();

  Stream<Result<List<MarketPair>>> watchMarkets();

  Future<Result<List<PricePoint>>> getPriceSeries({
    required String symbol,
    required MarketTimeframe timeframe,
  });

  Stream<Result<List<PricePoint>>> watchPriceSeries({
    required String symbol,
    required MarketTimeframe timeframe,
  });
}
