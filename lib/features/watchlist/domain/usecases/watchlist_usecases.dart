import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/watchlist/domain/entities/price_alert.dart';
import 'package:pulsetrade/features/watchlist/domain/repositories/watchlist_repository.dart';

class GetSavedPairsUseCase {
  const GetSavedPairsUseCase(this._repository);
  final WatchlistRepository _repository;

  Future<Result<List<String>>> call() => _repository.getSavedPairSymbols();
}

class ToggleSavedPairUseCase {
  const ToggleSavedPairUseCase(this._repository);
  final WatchlistRepository _repository;

  Future<Result<List<String>>> call(String symbol) =>
      _repository.toggleSavedPair(symbol);
}

class GetAlertsUseCase {
  const GetAlertsUseCase(this._repository);
  final WatchlistRepository _repository;

  Future<Result<List<PriceAlert>>> call() => _repository.getAlerts();
}

class CreateAlertUseCase {
  const CreateAlertUseCase(this._repository);
  final WatchlistRepository _repository;

  Future<Result<List<PriceAlert>>> call(PriceAlert alert) =>
      _repository.createAlert(alert);
}

class ToggleAlertUseCase {
  const ToggleAlertUseCase(this._repository);
  final WatchlistRepository _repository;

  Future<Result<List<PriceAlert>>> call(String id) =>
      _repository.toggleAlert(id);
}

class DeleteAlertUseCase {
  const DeleteAlertUseCase(this._repository);
  final WatchlistRepository _repository;

  Future<Result<List<PriceAlert>>> call(String id) =>
      _repository.deleteAlert(id);
}
