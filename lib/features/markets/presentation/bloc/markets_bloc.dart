import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/markets/domain/usecases/markets_usecases.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_event.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_state.dart';

class MarketsBloc extends Bloc<MarketsEvent, MarketsState> {
  MarketsBloc({
    required WatchMarketsUseCase watchMarkets,
  })  : _watchMarkets = watchMarkets,
        super(const MarketsState()) {
    on<MarketsStarted>(_onStarted, transformer: restartable());
    on<MarketsSearchChanged>(_onSearchChanged, transformer: restartable());
    on<MarketsFilterChanged>(_onFilterChanged);
    on<MarketsTimeframeChanged>(_onTimeframeChanged);
  }

  final WatchMarketsUseCase _watchMarkets;

  Future<void> _onStarted(
    MarketsStarted event,
    Emitter<MarketsState> emit,
  ) async {
    emit(state.copyWith(status: MarketsStatus.loading, clearError: true));

    await emit.forEach<Result<List<MarketPair>>>(
      _watchMarkets(),
      onData: (result) => result.fold(
        onFailure: (failure) => state.copyWith(
          status: MarketsStatus.error,
          errorMessage: failure.message,
        ),
        onSuccess: (markets) => state.copyWith(
          status: MarketsStatus.loaded,
          allMarkets: markets,
          filteredMarkets: _applyFilters(
            markets: markets,
            query: state.searchQuery,
            filter: state.filter,
          ),
          clearError: true,
        ),
      ),
      onError: (error, _) => state.copyWith(
        status: MarketsStatus.error,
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

  List<MarketPair> _applyFilters({
    required List<MarketPair> markets,
    required String query,
    required MarketFilter filter,
  }) {
    final normalized = query.toLowerCase();
    return markets.where((pair) {
      final matchesFilter = switch (filter) {
        MarketFilter.all => true,
        MarketFilter.gainers => pair.change24hPercent >= 0,
        MarketFilter.losers => pair.change24hPercent < 0,
      };
      if (!matchesFilter) return false;
      if (normalized.isEmpty) return true;

      return pair.symbol.toLowerCase().contains(normalized) ||
          pair.displayPair.toLowerCase().contains(normalized) ||
          pair.name.toLowerCase().contains(normalized);
    }).toList(growable: false);
  }
}
