import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/markets/domain/usecases/markets_usecases.dart';
import 'package:pulsetrade/features/order_book/domain/entities/order_book_entities.dart';
import 'package:pulsetrade/features/order_book/domain/usecases/watch_order_book_usecase.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_event.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_state.dart';

class OrderBookBloc extends Bloc<OrderBookEvent, OrderBookState> {
  OrderBookBloc({
    required WatchOrderBookUseCase watchOrderBook,
    required GetPriceSeriesUseCase getPriceSeries,
  })  : _watchOrderBook = watchOrderBook,
        _getPriceSeries = getPriceSeries,
        super(const OrderBookState()) {
    on<OrderBookPairSelected>(
      _onPairSelected,
      transformer: restartable(),
    );
    on<OrderBookTimeframeSelected>(
      _onTimeframeSelected,
      transformer: restartable(),
    );
  }

  final WatchOrderBookUseCase _watchOrderBook;
  final GetPriceSeriesUseCase _getPriceSeries;

  Future<void> _onPairSelected(
    OrderBookPairSelected event,
    Emitter<OrderBookState> emit,
  ) async {
    emit(
      state.copyWith(
        status: OrderBookStatus.loading,
        selectedSymbol: event.symbol,
        clearError: true,
      ),
    );

    final seriesResult = await _getPriceSeries(
      symbol: event.symbol,
      timeframe: state.timeframe,
    );

    seriesResult.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: OrderBookStatus.error,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (series) => emit(
        state.copyWith(priceSeries: series),
      ),
    );

    await emit.forEach<Result<OrderBookSnapshot>>(
      _watchOrderBook(event.symbol),
      onData: (result) => result.fold(
        onFailure: (failure) => state.copyWith(
          status: OrderBookStatus.error,
          errorMessage: failure.message,
        ),
        onSuccess: (snapshot) {
          final updatedSeries = _syncSeriesTip(
            state.priceSeries,
            snapshot.markPrice,
          );
          return state.copyWith(
            status: OrderBookStatus.loaded,
            snapshot: snapshot,
            priceSeries: updatedSeries,
            clearError: true,
          );
        },
      ),
      onError: (error, _) => state.copyWith(
        status: OrderBookStatus.error,
        errorMessage: error.toString(),
      ),
    );
  }

  Future<void> _onTimeframeSelected(
    OrderBookTimeframeSelected event,
    Emitter<OrderBookState> emit,
  ) async {
    emit(state.copyWith(timeframe: event.timeframe));
    final seriesResult = await _getPriceSeries(
      symbol: state.selectedSymbol,
      timeframe: event.timeframe,
    );

    seriesResult.fold(
      onFailure: (failure) => emit(
        state.copyWith(errorMessage: failure.message),
      ),
      onSuccess: (series) => emit(
        state.copyWith(priceSeries: series, clearError: true),
      ),
    );
  }

  List<PricePoint> _syncSeriesTip(List<PricePoint> current, double markPrice) {
    if (current.isEmpty) return current;
    final last = current.last;
    return [
      ...current.sublist(0, current.length - 1),
      PricePoint(
        index: last.index,
        timestamp: last.timestamp,
        price: markPrice,
      ),
    ];
  }
}
