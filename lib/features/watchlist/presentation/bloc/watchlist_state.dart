import 'package:equatable/equatable.dart';
import 'package:pulsetrade/features/watchlist/domain/entities/price_alert.dart';

enum WatchlistStatus { initial, loading, loaded, error }

class WatchlistState extends Equatable {
  const WatchlistState({
    this.status = WatchlistStatus.initial,
    this.savedPairSymbols = const [],
    this.alerts = const [],
    this.errorMessage,
  });

  final WatchlistStatus status;
  final List<String> savedPairSymbols;
  final List<PriceAlert> alerts;
  final String? errorMessage;

  bool isSaved(String symbol) => savedPairSymbols.contains(symbol);

  WatchlistState copyWith({
    WatchlistStatus? status,
    List<String>? savedPairSymbols,
    List<PriceAlert>? alerts,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WatchlistState(
      status: status ?? this.status,
      savedPairSymbols: savedPairSymbols ?? this.savedPairSymbols,
      alerts: alerts ?? this.alerts,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        savedPairSymbols,
        alerts,
        errorMessage,
      ];
}
