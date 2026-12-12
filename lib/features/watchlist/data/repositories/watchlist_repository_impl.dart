import 'package:pulsetrade/core/error/app_failure.dart';
import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/watchlist/data/datasources/watchlist_local_data_source.dart';
import 'package:pulsetrade/features/watchlist/domain/entities/price_alert.dart';
import 'package:pulsetrade/features/watchlist/domain/repositories/watchlist_repository.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  const WatchlistRepositoryImpl(this._localDataSource);

  final WatchlistLocalDataSource _localDataSource;

  @override
  Future<Result<List<String>>> getSavedPairSymbols() async {
    try {
      return Success(await _localDataSource.getSavedPairSymbols());
    } catch (e) {
      return FailureResult(
        CacheFailure(
          message: 'Failed to load saved watchlist pairs.',
          cause: e,
        ),
      );
    }
  }

  @override
  Future<Result<List<String>>> toggleSavedPair(String symbol) async {
    try {
      return Success(await _localDataSource.toggleSavedPair(symbol));
    } catch (e) {
      return FailureResult(
        CacheFailure(
          message: 'Failed to update watchlist for $symbol.',
          cause: e,
        ),
      );
    }
  }

  @override
  Future<Result<List<PriceAlert>>> getAlerts() async {
    try {
      return Success(await _localDataSource.getAlerts());
    } catch (e) {
      return FailureResult(
        CacheFailure(
          message: 'Failed to load price alerts.',
          cause: e,
        ),
      );
    }
  }

  @override
  Future<Result<List<PriceAlert>>> createAlert(PriceAlert alert) async {
    if (alert.targetPrice <= 0) {
      return const FailureResult(
        ValidationFailure(
          message: 'Target price must be greater than zero.',
        ),
      );
    }
    try {
      return Success(await _localDataSource.createAlert(alert));
    } catch (e) {
      return FailureResult(
        CacheFailure(
          message: 'Failed to save price alert.',
          cause: e,
        ),
      );
    }
  }

  @override
  Future<Result<List<PriceAlert>>> toggleAlert(String id) async {
    try {
      return Success(await _localDataSource.toggleAlert(id));
    } on StateError catch (e) {
      return FailureResult(NotFoundFailure(message: e.message, cause: e));
    } catch (e) {
      return FailureResult(
        CacheFailure(
          message: 'Failed to toggle price alert.',
          cause: e,
        ),
      );
    }
  }

  @override
  Future<Result<List<PriceAlert>>> deleteAlert(String id) async {
    try {
      return Success(await _localDataSource.deleteAlert(id));
    } catch (e) {
      return FailureResult(
        CacheFailure(
          message: 'Failed to remove price alert.',
          cause: e,
        ),
      );
    }
  }
}
