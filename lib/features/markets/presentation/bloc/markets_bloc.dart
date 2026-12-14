import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pulsetrade/core/network/binance_ws_client.dart';
import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/markets/domain/usecases/markets_usecases.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_event.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_state.dart';

class MarketsBloc extends Bloc<MarketsEvent, MarketsState> {
  MarketsBloc({
    required WatchMarketsUseCase watchMarkets,
    Stream<WsConnectionState>? connectionStateStream,
  })  : _watchMarkets = watchMarkets,
        super(const MarketsState()) {
    on<MarketsStarted>(_onStarted, transformer: restartable());
    on<MarketsSearchChanged>(_onSearchChanged, transformer: restartable());
    on<MarketsFilterChanged>(_onFilterChanged);
    on<MarketsTimeframeChanged>(_onTimeframeChanged);
    on<MarketsWatchlistSynced>(_onWatchlistSynced);
    on<MarketsConnectionChanged>(_onConnectionChanged);

    if (connectionStateStream != null) {
      _connectionSub = connectionStateStream.listen((wsState) {
        if (!isClosed) {
          add(MarketsConnectionChanged(wsState));
        }
      });
    }
  }

  final WatchMarketsUseCase _watchMarkets;
  StreamSubscription<WsConnectionState>? _connectionSub;

  @override
  Future<void> close() async {
    await _connectionSub?.cancel();
    return super.close();
  }

  void _onConnectionChanged(
    MarketsConnectionChanged event,
    Emitter<MarketsState> emit,
  ) {
    final nextStatus = switch (event.wsState) {
      WsConnectionState.connected => MarketConnectionStatus.live,
      WsConnectionState.connecting ||
      WsConnectionState.reconnecting =>
        MarketConnectionStatus.reconnecting,
      WsConnectionState.disconnected => MarketConnectionStatus.offline,
    };
    emit(state.copyWith(connectionStatus: nextStatus));
  }

  Future<void> _onStarted(
    MarketsStarted event,
    Emitter<MarketsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: MarketsStatus.loading,
        connectionStatus: MarketConnectionStatus.reconnecting,
        clearError: true,
      ),
    );

    await emit.forEach<Result<List<MarketPair>>>(
      _watchMarkets(),
      onData: (result) => result.fold(
        onFailure: (failure) => state.copyWith(
          status: MarketsStatus.error,
          connectionStatus: MarketConnectionStatus.offline,
          errorMessage: failure.message,
        ),
        onSuccess: (markets) => state.copyWith(
          status: MarketsStatus.loaded,
          connectionStatus: MarketConnectionStatus.live,
          allMarkets: markets,
          filteredMarkets: _applyFilters(
            markets: markets,
            query: state.searchQuery,
            filter: state.filter,
            watchlistSymbols: state.watchlistSymbols,
          ),
          clearError: true,
        ),
      ),
      onError: (error, _) => state.copyWith(
        status: MarketsStatus.error,
        connectionStatus: MarketConnectionStatus.offline,
        errorMessage: error.toString(),
      ),
    );
  }

  void _onSearchChanged(
    MarketsSearchChanged event,
    Emitter<MarketsState> emit,
  ) {
    final nextQuery = event.query.trim();
    emit(
      state.copyWith(
        searchQuery: nextQuery,
        filteredMarkets: _applyFilters(
          markets: state.allMarkets,
          query: nextQuery,
          filter: state.filter,
          watchlistSymbols: state.watchlistSymbols,
        ),
      ),
    );
  }

  void _onFilterChanged(
    MarketsFilterChanged event,
    Emitter<MarketsState> emit,
  ) {
    emit(
      state.copyWith(
        filter: event.filter,
        filteredMarkets: _applyFilters(
          markets: state.allMarkets,
          query: state.searchQuery,
          filter: event.filter,
          watchlistSymbols: state.watchlistSymbols,
        ),
      ),
    );
  }

  void _onTimeframeChanged(
    MarketsTimeframeChanged event,
    Emitter<MarketsState> emit,
  ) {
    emit(state.copyWith(timeframe: event.timeframe));
  }

  void _onWatchlistSynced(
    MarketsWatchlistSynced event,
    Emitter<MarketsState> emit,
  ) {
    emit(
      state.copyWith(
        watchlistSymbols: event.savedSymbols,
        filteredMarkets: _applyFilters(
          markets: state.allMarkets,
          query: state.searchQuery,
          filter: state.filter,
          watchlistSymbols: event.savedSymbols,
        ),
      ),
    );
  }

  List<MarketPair> _applyFilters({
    required List<MarketPair> markets,
    required String query,
    required MarketFilter filter,
    required Set<String> watchlistSymbols,
  }) {
    final normalizedQuery = _normalizeSymbol(query);

    final matches = markets.where((pair) {
      if (filter == MarketFilter.watchlist &&
          !watchlistSymbols.contains(pair.symbol)) {
        return false;
      }

      if (normalizedQuery.isEmpty) return true;

      return _normalizeSymbol(pair.symbol).contains(normalizedQuery) ||
          _normalizeSymbol(pair.compactSymbol).contains(normalizedQuery) ||
          pair.name.toLowerCase().contains(query.toLowerCase());
    }).toList();

    if (filter == MarketFilter.topMovers) {
      matches.sort(
        (a, b) =>
            b.change24hPercent.abs().compareTo(a.change24hPercent.abs()),
      );
    }

    return List<MarketPair>.unmodifiable(matches);
  }

  String _normalizeSymbol(String input) {
    return input
        .toLowerCase()
        .replaceAll('-', '')
        .replaceAll('/', '')
        .replaceAll(' ', '');
  }
}
