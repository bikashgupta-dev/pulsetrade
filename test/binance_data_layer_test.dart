import 'dart:async';
import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pulsetrade/core/error/app_failure.dart';
import 'package:pulsetrade/core/network/binance_api_client.dart';
import 'package:pulsetrade/core/network/binance_ws_client.dart';
import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/core/utils/json_parsers.dart';
import 'package:pulsetrade/features/markets/data/datasources/binance_market_data_source.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/markets/domain/usecases/markets_usecases.dart';
import 'package:pulsetrade/features/order_book/data/datasources/binance_order_book_data_source.dart';
import 'package:pulsetrade/features/order_book/domain/entities/order_book_entities.dart';
import 'package:pulsetrade/features/order_book/domain/usecases/watch_order_book_usecase.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_bloc.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_event.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_state.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class MockDio extends Mock implements Dio {}

class MockWatchOrderBookUseCase extends Mock implements WatchOrderBookUseCase {}

class MockWatchPriceSeriesUseCase extends Mock
    implements WatchPriceSeriesUseCase {}

class FakeWebSocketSink implements WebSocketSink {
  final StreamController<dynamic> _controller =
      StreamController<dynamic>.broadcast();
  final List<Map<String, dynamic>> sentFrames = [];

  @override
  void add(dynamic data) {
    if (data is String) {
      sentFrames.add(jsonDecode(data) as Map<String, dynamic>);
    }
    if (!_controller.isClosed) {
      _controller.add(data);
    }
  }

  @override
  void addError(Object error, [StackTrace? stackTrace]) {
    if (!_controller.isClosed) {
      _controller.addError(error, stackTrace);
    }
  }

  @override
  Future<dynamic> addStream(Stream<dynamic> stream) =>
      _controller.addStream(stream);

  @override
  Future<dynamic> close([int? closeCode, String? closeReason]) =>
      _controller.close();

  @override
  Future<dynamic> get done => _controller.done;
}

class FakeWebSocketChannel extends Fake implements WebSocketChannel {
  FakeWebSocketChannel({Completer<void>? readyCompleter})
      : _readyCompleter = readyCompleter ?? (Completer<void>()..complete());

  final Completer<void> _readyCompleter;
  final StreamController<dynamic> incoming =
      StreamController<dynamic>.broadcast();
  final FakeWebSocketSink fakeSink = FakeWebSocketSink();

  List<Map<String, dynamic>> get sentFrames => fakeSink.sentFrames;

  @override
  Future<void> get ready => _readyCompleter.future;

  @override
  int? get closeCode => null;

  @override
  String? get closeReason => null;

  @override
  String? get protocol => null;

  @override
  Stream<dynamic> get stream => incoming.stream;

  @override
  WebSocketSink get sink => fakeSink;

  void emitServerMessage(Map<String, dynamic> payload) {
    incoming.add(jsonEncode(payload));
  }

  Future<void> simulateDrop() async {
    await incoming.close();
  }
}

void main() {
  group('JsonParsers', () {
    test('safely parses numeric strings and rejects invalid values', () {
      expect(JsonParsers.parseDouble('94280.50'), 94280.50);
      expect(JsonParsers.parseDouble(123.45), 123.45);
      expect(JsonParsers.parseDouble('NaN', fallback: 1.0), 1.0);
      expect(JsonParsers.tryParseDouble('not-a-number'), isNull);
      expect(JsonParsers.tryParseDouble(null), isNull);
      expect(JsonParsers.parseInt('100'), 100);
      expect(JsonParsers.parseInt('bad', fallback: -1), -1);
    });
  });

  group('BinanceApiClient', () {
    late MockDio mockDio;
    late BinanceApiClient client;

    setUp(() {
      mockDio = MockDio();
      client = BinanceApiClient(dio: mockDio);
    });

    test('maps DioException HTTP 404 and timeouts into AppFailure', () async {
      when(
        () => mockDio.get<dynamic>(
          '/depth',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/depth'),
          response: Response(
            requestOptions: RequestOptions(path: '/depth'),
            statusCode: 404,
            data: {'code': -1121, 'msg': 'Invalid symbol.'},
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      final result = await client.get<String>(
        '/depth',
        decoder: (_) => 'ok',
      );

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<NotFoundFailure>());
      expect(result.failureOrNull?.message, 'Invalid symbol.');

      when(
        () => mockDio.get<dynamic>(
          '/ticker/24hr',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/ticker/24hr'),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      final timeoutResult = await client.get<String>(
        '/ticker/24hr',
        decoder: (_) => 'ok',
      );
      expect(timeoutResult.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('BinanceWsClient', () {
    test('awaits ready before SUBSCRIBE and reconnects with active streams',
        () async {
      final channels = <FakeWebSocketChannel>[];
      final readyCompleter = Completer<void>();

      final wsClient = BinanceWsClient(
        initialBackoff: const Duration(milliseconds: 20),
        maxBackoff: const Duration(milliseconds: 40),
        channelFactory: (_) {
          final ch = FakeWebSocketChannel(
            readyCompleter: channels.isEmpty ? readyCompleter : null,
          );
          channels.add(ch);
          return ch;
        },
      );

      final received = <Map<String, dynamic>>[];
      final sub = wsClient.streamFor('btcusdt@ticker').listen(received.add);

      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(channels, hasLength(1));
      expect(channels.first.sentFrames, isEmpty);

      readyCompleter.complete();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(channels.first.sentFrames, hasLength(1));
      expect(channels.first.sentFrames.first['method'], 'SUBSCRIBE');
      expect(channels.first.sentFrames.first['params'], ['btcusdt@ticker']);

      channels.first.emitServerMessage({
        'stream': 'btcusdt@ticker',
        'data': {'s': 'BTCUSDT', 'c': '95000.00'},
      });
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(received, hasLength(1));
      expect(received.first['c'], '95000.00');

      // Drop socket -> triggers exponential backoff reconnect and re-SUBSCRIBE.
      await channels.first.simulateDrop();
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(channels.length, greaterThanOrEqualTo(2));
      expect(channels[1].sentFrames.first['method'], 'SUBSCRIBE');
      expect(channels[1].sentFrames.first['params'], ['btcusdt@ticker']);

      await sub.cancel();
      await wsClient.dispose();
    });
  });

  group('BinanceMarketDataSource & BinanceOrderBookDataSource', () {
    late MockDio mockDio;
    late BinanceApiClient apiClient;
    late FakeWebSocketChannel wsChannel;
    late BinanceWsClient wsClient;
    late BinanceMarketDataSource marketDataSource;
    late BinanceOrderBookDataSource orderBookDataSource;

    setUp(() {
      mockDio = MockDio();
      apiClient = BinanceApiClient(dio: mockDio);
      wsChannel = FakeWebSocketChannel();
      wsClient = BinanceWsClient(channelFactory: (_) => wsChannel);
      marketDataSource = BinanceMarketDataSource(
        apiClient: apiClient,
        wsClient: wsClient,
        symbols: const ['BTCUSDT', 'ETHUSDT'],
      );
      orderBookDataSource = BinanceOrderBookDataSource(
        apiClient: apiClient,
        wsClient: wsClient,
      );
    });

    tearDown(() async {
      await wsClient.dispose();
    });

    test('parses /ticker/24hr and /klines safely into domain entities',
        () async {
      when(
        () => mockDio.get<dynamic>(
          '/ticker/24hr',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/ticker/24hr'),
          data: [
            {
              'symbol': 'BTCUSDT',
              'lastPrice': '94500.25',
              'priceChangePercent': '2.45',
              'highPrice': '95200.00',
              'lowPrice': '92000.00',
              'quoteVolume': '1850000000.00',
            },
            {
              'symbol': 'ETHUSDT',
              'lastPrice': '3450.10',
              'priceChangePercent': '-1.15',
              'highPrice': '3520.00',
              'lowPrice': '3380.00',
              'quoteVolume': '940000000.00',
            },
          ],
        ),
      );

      final marketsResult = await marketDataSource.fetchMarkets();
      expect(marketsResult.isSuccess, isTrue);
      final markets = marketsResult.valueOrNull!;
      expect(markets, hasLength(2));
      expect(markets.first.symbol, 'BTC-USDT');
      expect(markets.first.price, 94500.25);
      expect(markets.last.symbol, 'ETH-USDT');
      expect(markets.last.isBullish, isFalse);

      when(
        () => mockDio.get<dynamic>(
          '/klines',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/klines'),
          data: [
            [1700000000000, '94000.0', '94600.0', '93900.0', '94500.0', '125.4'],
            [1700003600000, '94500.0', '94900.0', '94400.0', '94800.0', '98.2'],
          ],
        ),
      );

      final klinesResult = await marketDataSource.fetchPriceSeries(
        symbol: 'BTC-USDT',
        timeframe: MarketTimeframe.h1,
      );
      expect(klinesResult.isSuccess, isTrue);
      final points = klinesResult.valueOrNull!;
      expect(points, hasLength(2));
      expect(points.last.price, 94800.0);
      expect(points.last.open, 94500.0);
      expect(points.last.high, 94900.0);
    });

    test('applies /depth snapshot and @depth@100ms diff updates', () async {
      when(
        () => mockDio.get<dynamic>(
          '/depth',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/depth'),
          data: {
            'lastUpdateId': 100,
            'bids': [
              ['94500.00', '1.50'],
              ['94490.00', '2.00'],
            ],
            'asks': [
              ['94510.00', '1.20'],
              ['94520.00', '3.00'],
            ],
          },
        ),
      );

      final snapshots = <OrderBookSnapshot>[];
      final sub = orderBookDataSource.watchOrderBook('BTC-USDT').listen((res) {
        final value = res.valueOrNull;
        if (value != null) snapshots.add(value);
      });

      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(snapshots, isNotEmpty);
      expect(snapshots.last.bids.first.price, 94500.00);
      expect(snapshots.last.asks.first.price, 94510.00);

      // Remove 94510 ask (qty 0) and add tighter 94505 ask
      wsChannel.emitServerMessage({
        'stream': 'btcusdt@depth@100ms',
        'data': {
          'U': 101,
          'u': 102,
          'b': [
            ['94501.00', '2.50'],
          ],
          'a': [
            ['94510.00', '0'],
            ['94505.00', '0.80'],
          ],
        },
      });

      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(snapshots.last.bids.first.price, 94501.00);
      expect(snapshots.last.asks.first.price, 94505.00);
      expect(snapshots.last.spread, 4.0);

      await sub.cancel();
    });
  });

  group('OrderBookBloc', () {
    late MockWatchOrderBookUseCase watchOrderBook;
    late MockWatchPriceSeriesUseCase watchPriceSeries;

    setUp(() {
      watchOrderBook = MockWatchOrderBookUseCase();
      watchPriceSeries = MockWatchPriceSeriesUseCase();
    });

    blocTest<OrderBookBloc, OrderBookState>(
      'emits loaded snapshot and kline series when pair is selected',
      build: () {
        final snapshot = OrderBookSnapshot(
          symbol: 'BTC-USDT',
          markPrice: 94500.0,
          bids: const [
            OrderBookLevel(
              price: 94499.0,
              size: 1.0,
              total: 1.0,
              depthRatio: 1.0,
            ),
          ],
          asks: const [
            OrderBookLevel(
              price: 94501.0,
              size: 1.0,
              total: 1.0,
              depthRatio: 1.0,
            ),
          ],
          spread: 2.0,
          spreadPercent: 0.0021,
          updatedAt: DateTime.utc(2026, 1, 1),
        );
        final points = [
          PricePoint(
            index: 0,
            timestamp: DateTime.utc(2026, 1, 1),
            price: 94500.0,
          ),
        ];

        when(() => watchOrderBook('BTC-USDT')).thenAnswer(
          (_) => Stream.value(Success<OrderBookSnapshot>(snapshot)),
        );
        when(
          () => watchPriceSeries(
            symbol: 'BTC-USDT',
            timeframe: MarketTimeframe.h1,
          ),
        ).thenAnswer(
          (_) => Stream.value(Success<List<PricePoint>>(points)),
        );

        return OrderBookBloc(
          watchOrderBook: watchOrderBook,
          watchPriceSeries: watchPriceSeries,
        );
      },
      act: (bloc) => bloc.add(const OrderBookPairSelected('BTC-USDT')),
      expect: () => [
        isA<OrderBookState>()
            .having((s) => s.status, 'status', OrderBookStatus.loading)
            .having((s) => s.selectedSymbol, 'symbol', 'BTC-USDT'),
        isA<OrderBookState>()
            .having((s) => s.status, 'status', OrderBookStatus.loaded)
            .having((s) => s.snapshot?.markPrice, 'markPrice', 94500.0),
        isA<OrderBookState>()
            .having((s) => s.priceSeries.length, 'series length', 1),
      ],
    );
  });
}
