import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pulsetrade/features/watchlist/domain/entities/price_alert.dart';
import 'package:pulsetrade/features/watchlist/domain/usecases/watchlist_usecases.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_state.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  WatchlistBloc({
    required GetSavedPairsUseCase getSavedPairs,
    required ToggleSavedPairUseCase toggleSavedPair,
    required GetAlertsUseCase getAlerts,
    required CreateAlertUseCase createAlert,
    required ToggleAlertUseCase toggleAlert,
    required DeleteAlertUseCase deleteAlert,
  })  : _getSavedPairs = getSavedPairs,
        _toggleSavedPair = toggleSavedPair,
        _getAlerts = getAlerts,
        _createAlert = createAlert,
        _toggleAlert = toggleAlert,
        _deleteAlert = deleteAlert,
        super(const WatchlistState()) {
    on<WatchlistStarted>(_onStarted);
    on<WatchlistPairToggled>(_onPairToggled);
    on<WatchlistAlertCreated>(_onAlertCreated);
    on<WatchlistAlertToggled>(_onAlertToggled);
    on<WatchlistAlertDeleted>(_onAlertDeleted);
    on<WatchlistPricesUpdated>(_onPricesUpdated);
  }

  final GetSavedPairsUseCase _getSavedPairs;
  final ToggleSavedPairUseCase _toggleSavedPair;
  final GetAlertsUseCase _getAlerts;
  final CreateAlertUseCase _createAlert;
  final ToggleAlertUseCase _toggleAlert;
  final DeleteAlertUseCase _deleteAlert;

  Future<void> _onStarted(
    WatchlistStarted event,
    Emitter<WatchlistState> emit,
  ) async {
    emit(state.copyWith(status: WatchlistStatus.loading, clearError: true));

    final pairsResult = await _getSavedPairs();
    final alertsResult = await _getAlerts();

    final pairs = pairsResult.valueOrNull;
    final alerts = alertsResult.valueOrNull;
    final failure = pairsResult.failureOrNull ?? alertsResult.failureOrNull;

    if (failure != null) {
      emit(
        state.copyWith(
          status: WatchlistStatus.error,
          errorMessage: failure.message,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: WatchlistStatus.loaded,
        savedPairSymbols: pairs ?? const [],
        alerts: alerts ?? const [],
        clearError: true,
      ),
    );
  }

  Future<void> _onPairToggled(
    WatchlistPairToggled event,
    Emitter<WatchlistState> emit,
  ) async {
    final result = await _toggleSavedPair(event.symbol);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (pairs) => emit(
        state.copyWith(
          status: WatchlistStatus.loaded,
          savedPairSymbols: pairs,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onAlertCreated(
    WatchlistAlertCreated event,
    Emitter<WatchlistState> emit,
  ) async {
    final alert = PriceAlert(
      id: '${event.pairSymbol}-${DateTime.now().microsecondsSinceEpoch}',
      pairSymbol: event.pairSymbol,
      targetPrice: event.targetPrice,
      condition: event.condition,
      isActive: true,
      createdAt: DateTime.now(),
    );

    final result = await _createAlert(alert);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (alerts) => emit(
        state.copyWith(
          status: WatchlistStatus.loaded,
          alerts: alerts,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onAlertToggled(
    WatchlistAlertToggled event,
    Emitter<WatchlistState> emit,
  ) async {
    final result = await _toggleAlert(event.id);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (alerts) => emit(
        state.copyWith(alerts: alerts, clearError: true),
      ),
    );
  }

  Future<void> _onAlertDeleted(
    WatchlistAlertDeleted event,
    Emitter<WatchlistState> emit,
  ) async {
    final result = await _deleteAlert(event.id);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (alerts) => emit(
        state.copyWith(alerts: alerts, clearError: true),
      ),
    );
  }

  Future<void> _onPricesUpdated(
    WatchlistPricesUpdated event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state.alerts.isEmpty || event.markets.isEmpty) return;

    final priceBySymbol = <String, double>{
      for (final m in event.markets) m.symbol: m.price,
    };

    var hasChanges = false;
    final updatedAlerts = <PriceAlert>[];

    for (final alert in state.alerts) {
      if (alert.isActive && !alert.isTriggered) {
        final currentPrice = priceBySymbol[alert.pairSymbol];
        if (currentPrice != null) {
          final triggered = alert.condition == AlertCondition.above
              ? currentPrice >= alert.targetPrice
              : currentPrice <= alert.targetPrice;
          if (triggered) {
            hasChanges = true;
            final updated = alert.copyWith(isTriggered: true);
            updatedAlerts.add(updated);
            await _createAlert(updated);
            continue;
          }
        }
      }
      updatedAlerts.add(alert);
    }

    if (hasChanges) {
      emit(state.copyWith(alerts: updatedAlerts));
    }
  }
}
