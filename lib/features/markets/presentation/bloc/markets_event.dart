import 'package:equatable/equatable.dart';
import 'package:pulsetrade/core/network/binance_ws_client.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';

sealed class MarketsEvent extends Equatable {
  const MarketsEvent();

  @override
  List<Object?> get props => [];
}

final class MarketsStarted extends MarketsEvent {
  const MarketsStarted();
}

final class MarketsSearchChanged extends MarketsEvent {
  const MarketsSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class MarketsFilterChanged extends MarketsEvent {
  const MarketsFilterChanged(this.filter);

  final MarketFilter filter;

  @override
  List<Object?> get props => [filter];
}

final class MarketsTimeframeChanged extends MarketsEvent {
  const MarketsTimeframeChanged(this.timeframe);

  final MarketTimeframe timeframe;

  @override
  List<Object?> get props => [timeframe];
}

final class MarketsWatchlistSynced extends MarketsEvent {
  const MarketsWatchlistSynced(this.savedSymbols);

  final Set<String> savedSymbols;

  @override
  List<Object?> get props => [savedSymbols];
}

final class MarketsConnectionChanged extends MarketsEvent {
  const MarketsConnectionChanged(this.wsState);

  final WsConnectionState wsState;

  @override
  List<Object?> get props => [wsState];
}
