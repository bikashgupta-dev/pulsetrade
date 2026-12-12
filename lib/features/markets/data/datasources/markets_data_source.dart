import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';

/// Data source abstraction implemented by both [BinanceMarketDataSource]
/// and [SimulatedMarketDataSource].
abstract interface class MarketsDataSource {
  Future<Result<List<MarketPair>>> fetchMarkets();

  Stream<Result<List<MarketPair>>> watchMarkets();

  Future<Result<List<PricePoint>>> fetchPriceSeries({
    required String symbol,
    required MarketTimeframe timeframe,
  });

  Stream<Result<List<PricePoint>>> watchPriceSeries({
    required String symbol,
    required MarketTimeframe timeframe,
  });
}
