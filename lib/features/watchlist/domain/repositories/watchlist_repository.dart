import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/watchlist/domain/entities/price_alert.dart';

/// Contract for persisting saved pairs and user-configured price alerts.
abstract interface class WatchlistRepository {
  Future<Result<List<String>>> getSavedPairSymbols();

  Future<Result<List<String>>> toggleSavedPair(String symbol);

  Future<Result<List<PriceAlert>>> getAlerts();

  Future<Result<List<PriceAlert>>> createAlert(PriceAlert alert);

  Future<Result<List<PriceAlert>>> toggleAlert(String id);

  Future<Result<List<PriceAlert>>> deleteAlert(String id);
}
