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
    required WatchPriceSeriesUseCase watchPriceSeries,
  })  : _watchOrderBook = watchOrderBook,
        _watchPriceSeries = watchPriceSeries,
        super(const OrderBookState()) {
    on<OrderBookPairSelected>(_onPairSelected);
    on<OrderBookTimeframeSelected>(_onTimeframeSelected);
    on<OrderBookDepthRequested>(
      _onDepthRequested,
      transformer: restartable(),
    );
    on<OrderBookSeriesRequested>(
      _onSeriesRequested,
      transformer: restartable(),
    );
  }

  final WatchOrderBookUseCase _watchOrderBook;
  final WatchPriceSeriesUseCase _watchPriceSeries;

  void _onPairSelected(
    OrderBookPairSelected event,
    Emitter<OrderBookState> emit,
  ) {
    emit(
      state.copyWith(
        status: OrderBookStatus.loading,
        selectedSymbol: event.symbol,
        priceSeries: const [],
        clearError: true,
      ),
    );
    add(OrderBookDepthRequested(event.symbol));
    add(
      OrderBookSeriesRequested(
        symbol: event.symbol,
        timeframe: state.timeframe,
      ),
    );
  }

  void _onTimeframeSelected(
    OrderBookTimeframeSelected event,
    Emitter<OrderBookState> emit,
  ) {
    emit(state.copyWith(timeframe: event.timeframe));
    add(
      OrderBookSeriesRequested(
        symbol: state.selectedSymbol,
        timeframe: event.timeframe,
      ),
    );
  }

  Future<void> _onDepthRequested(
    OrderBookDepthRequested event,
    Emitter<OrderBookState> emit,
  ) async {
    await emit.forEach<Result<OrderBookSnapshot>>(
      _watchOrderBook(event.symbol),
      onData: (result) => result.fold(
        onFailure: (failure) => state.copyWith(
          status: OrderBookStatus.error,
          errorMessage: failure.message,
        ),
        onSuccess: (snapshot) => state.copyWith(
          status: OrderBookStatus.loaded,
          snapshot: snapshot,
          clearError: true,
        ),
      ),
      onError: (error, _) => state.copyWith(
        status: OrderBookStatus.error,
        errorMessage: error.toString(),
      ),
    );
  }

  Future<void> _onSeriesRequested(
    OrderBookSeriesRequested event,
    Emitter<OrderBookState> emit,
  ) async {
    await emit.forEach<Result<List<PricePoint>>>(
      _watchPriceSeries(symbol: event.symbol, timeframe: event.timeframe),
      onData: (result) => result.fold(
        onFailure: (failure) => state.copyWith(
          errorMessage: failure.message,
        ),
        onSuccess: (series) => state.copyWith(
          priceSeries: series,
          clearError: true,
        ),
      ),
      onError: (error, _) => state.copyWith(
        errorMessage: error.toString(),
      ),
    );
  }
}
