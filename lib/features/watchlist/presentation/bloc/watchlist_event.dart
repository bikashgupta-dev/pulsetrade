import 'package:equatable/equatable.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/watchlist/domain/entities/price_alert.dart';

sealed class WatchlistEvent extends Equatable {
  const WatchlistEvent();

  @override
  List<Object?> get props => [];
}

final class WatchlistStarted extends WatchlistEvent {
  const WatchlistStarted();
}

final class WatchlistPairToggled extends WatchlistEvent {
  const WatchlistPairToggled(this.symbol);

  final String symbol;

  @override
  List<Object?> get props => [symbol];
}

final class WatchlistAlertCreated extends WatchlistEvent {
  const WatchlistAlertCreated({
    required this.pairSymbol,
    required this.targetPrice,
    required this.condition,
  });

  final String pairSymbol;
  final double targetPrice;
  final AlertCondition condition;

  @override
  List<Object?> get props => [pairSymbol, targetPrice, condition];
}

final class WatchlistAlertToggled extends WatchlistEvent {
  const WatchlistAlertToggled(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

final class WatchlistAlertDeleted extends WatchlistEvent {
  const WatchlistAlertDeleted(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

final class WatchlistPricesUpdated extends WatchlistEvent {
  const WatchlistPricesUpdated(this.markets);

  final List<MarketPair> markets;

  @override
  List<Object?> get props => [markets];
}
