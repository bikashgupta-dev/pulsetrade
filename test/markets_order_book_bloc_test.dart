import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pulsetrade/core/network/binance_ws_client.dart';
import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/markets/domain/usecases/markets_usecases.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_bloc.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_event.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_state.dart';
import 'package:pulsetrade/features/order_book/domain/entities/order_book_entities.dart';
import 'package:pulsetrade/features/order_book/domain/usecases/watch_order_book_usecase.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_bloc.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_event.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_state.dart';

class MockWatchMarketsUseCase extends Mock implements WatchMarketsUseCase {}

class MockWatchOrderBookUseCase extends Mock implements WatchOrderBookUseCase {}

class MockWatchPriceSeriesUseCase extends Mock
    implements WatchPriceSeriesUseCase {}

void main() {
  setUpAll(() {
    registerFallbackValue(MarketTimeframe.h1);
  });

  group('MarketsBloc', () {
    late MockWatchMarketsUseCase watchMarkets;
    late StreamController<WsConnectionState> wsStateController;

    const btcInitial = MarketPair(
      symbol: 'BTC-USD',
      baseAsset: 'BTC',
      quoteAsset: 'USD',
      name: 'Bitcoin',
      price: 60000,
      change24hPercent: 1.5,
      volume24hUsd: 1000000,
      high24h: 61000,
      low24h: 59000,
      sparkline: [59500, 60000],
    );

    const btcUpdated = MarketPair(
      symbol: 'BTC-USD',
      baseAsset: 'BTC',
      quoteAsset: 'USD',
      name: 'Bitcoin',
      price: 60500,
      change24hPercent: 2.3,
      volume24hUsd: 1005000,
      high24h: 61000,
      low24h: 59000,
      sparkline: [59500, 60000, 60500],
    );

    setUp(() {
      watchMarkets = MockWatchMarketsUseCase();
      wsStateController = StreamController<WsConnectionState>.broadcast();
    });

    tearDown(() async {
      await wsStateController.close();
    });

    blocTest<MarketsBloc, MarketsState>(
      'emits loading then loaded markets on initial REST and @ticker updates',
      build: () {
        when(() => watchMarkets()).thenAnswer(
          (_) => Stream.fromIterable([
            const Success([btcInitial]),
            const Success([btcUpdated]),
          ]),
        );
        return MarketsBloc(watchMarkets: watchMarkets);
      },
      act: (bloc) => bloc.add(const MarketsStarted()),
      expect: () => [
        const MarketsState(
          status: MarketsStatus.loading,
          connectionStatus: MarketConnectionStatus.reconnecting,
        ),
        const MarketsState(
          status: MarketsStatus.loaded,
          connectionStatus: MarketConnectionStatus.live,
          allMarkets: [btcInitial],
          filteredMarkets: [btcInitial],
        ),
        const MarketsState(
          status: MarketsStatus.loaded,
          connectionStatus: MarketConnectionStatus.live,
          allMarkets: [btcUpdated],
          filteredMarkets: [btcUpdated],
        ),
      ],
    );

    blocTest<MarketsBloc, MarketsState>(
      'updates connectionStatus when WsConnectionState changes',
      build: () {
        when(() => watchMarkets()).thenAnswer((_) => const Stream.empty());
        return MarketsBloc(
          watchMarkets: watchMarkets,
          connectionStateStream: wsStateController.stream,
        );
      },
      act: (bloc) async {
        wsStateController.add(WsConnectionState.connected);
        wsStateController.add(WsConnectionState.reconnecting);
        wsStateController.add(WsConnectionState.disconnected);
      },
      expect: () => [
        const MarketsState(connectionStatus: MarketConnectionStatus.live),
        const MarketsState(
          connectionStatus: MarketConnectionStatus.reconnecting,
        ),
        const MarketsState(connectionStatus: MarketConnectionStatus.offline),
      ],
    );
  });

  group('OrderBookBloc', () {
    late MockWatchOrderBookUseCase watchOrderBook;
    late MockWatchPriceSeriesUseCase watchPriceSeries;

    final btcSnapshot = OrderBookSnapshot(
      symbol: 'BTC-USD',
      bids: const [
        OrderBookLevel(price: 60000, size: 1.5, total: 1.5, depthRatio: 1),
      ],
      asks: const [
        OrderBookLevel(price: 60010, size: 2.0, total: 2.0, depthRatio: 1),
      ],
      markPrice: 60005,
      spread: 10,
      spreadPercent: 0.016,
      updatedAt: DateTime(2026, 1, 1),
    );

    final ethSnapshot = OrderBookSnapshot(
      symbol: 'ETH-USD',
      bids: const [
        OrderBookLevel(price: 3000, size: 5.0, total: 5.0, depthRatio: 1),
      ],
      asks: const [
        OrderBookLevel(price: 3002, size: 4.0, total: 4.0, depthRatio: 1),
      ],
      markPrice: 3001,
      spread: 2,
      spreadPercent: 0.066,
      updatedAt: DateTime(2026, 1, 1),
    );

    final series1m = [
      PricePoint(index: 0, timestamp: DateTime(2026, 1, 1), price: 60000),
    ];
    final series15m = [
      PricePoint(index: 0, timestamp: DateTime(2026, 1, 1), price: 60100),
    ];

    setUp(() {
      watchOrderBook = MockWatchOrderBookUseCase();
      watchPriceSeries = MockWatchPriceSeriesUseCase();
    });

    blocTest<OrderBookBloc, OrderBookState>(
      'switches trading pair and streams new depth and price series',
      build: () {
        when(() => watchOrderBook('BTC-USD'))
            .thenAnswer((_) => Stream.value(Success(btcSnapshot)));
        when(() => watchOrderBook('ETH-USD'))
            .thenAnswer((_) => Stream.value(Success(ethSnapshot)));
        when(
          () => watchPriceSeries(
            symbol: any(named: 'symbol'),
            timeframe: any(named: 'timeframe'),
          ),
        ).thenAnswer((_) => Stream.value(Success(series1m)));
        return OrderBookBloc(
          watchOrderBook: watchOrderBook,
          watchPriceSeries: watchPriceSeries,
        );
      },
      act: (bloc) async {
        bloc.add(const OrderBookPairSelected('ETH-USD'));
      },
      verify: (_) {
        verify(() => watchOrderBook('ETH-USD')).called(1);
        verify(
          () => watchPriceSeries(
            symbol: 'ETH-USD',
            timeframe: MarketTimeframe.h1,
          ),
        ).called(1);
      },
      expect: () => [
        const OrderBookState(
          status: OrderBookStatus.loading,
          selectedSymbol: 'ETH-USD',
        ),
        OrderBookState(
          status: OrderBookStatus.loaded,
          selectedSymbol: 'ETH-USD',
          snapshot: ethSnapshot,
        ),
        OrderBookState(
          status: OrderBookStatus.loaded,
          selectedSymbol: 'ETH-USD',
          snapshot: ethSnapshot,
          priceSeries: series1m,
        ),
      ],
    );

    blocTest<OrderBookBloc, OrderBookState>(
      'switches timeframe and fetches updated price series',
      build: () {
        when(
          () => watchPriceSeries(
            symbol: 'BTC-USD',
            timeframe: MarketTimeframe.m15,
          ),
        ).thenAnswer((_) => Stream.value(Success(series15m)));
        return OrderBookBloc(
          watchOrderBook: watchOrderBook,
          watchPriceSeries: watchPriceSeries,
        );
      },
      act: (bloc) =>
          bloc.add(const OrderBookTimeframeSelected(MarketTimeframe.m15)),
      verify: (_) {
        verify(
          () => watchPriceSeries(
            symbol: 'BTC-USD',
            timeframe: MarketTimeframe.m15,
          ),
        ).called(1);
      },
      expect: () => [
        const OrderBookState(timeframe: MarketTimeframe.m15),
        OrderBookState(
          timeframe: MarketTimeframe.m15,
          priceSeries: series15m,
        ),
      ],
    );
  });
}
