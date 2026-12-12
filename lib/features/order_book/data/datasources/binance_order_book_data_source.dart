import 'dart:async';
import 'dart:collection';
import 'dart:math';

import 'package:pulsetrade/core/network/binance_api_client.dart';
import 'package:pulsetrade/core/network/binance_ws_client.dart';
import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/core/utils/json_parsers.dart';
import 'package:pulsetrade/features/markets/data/models/binance_symbol_mapper.dart';
import 'package:pulsetrade/features/order_book/data/datasources/order_book_data_source.dart';
import 'package:pulsetrade/features/order_book/domain/entities/order_book_entities.dart';

class DepthRestSnapshot {
  const DepthRestSnapshot({
    required this.lastUpdateId,
    required this.bids,
    required this.asks,
  });

  final int lastUpdateId;
  final Map<double, double> bids;
  final Map<double, double> asks;
}

/// Live Binance Spot REST `/depth` + WebSocket `@depth@100ms` data source.
class BinanceOrderBookDataSource implements OrderBookDataSource {
  BinanceOrderBookDataSource({
    required BinanceApiClient apiClient,
    required BinanceWsClient wsClient,
  })  : _apiClient = apiClient,
        _wsClient = wsClient;

  final BinanceApiClient _apiClient;
  final BinanceWsClient _wsClient;

  Future<Result<DepthRestSnapshot>> fetchSnapshot(
    String symbol, {
    int limit = 20,
  }) {
    final exchangeSymbol = BinanceSymbolMapper.toExchangeSymbol(symbol);
    return _apiClient.get<DepthRestSnapshot>(
      '/depth',
      queryParameters: {
        'symbol': exchangeSymbol,
        'limit': limit,
      },
      decoder: _decodeRestSnapshot,
    );
  }

  @override
  Stream<Result<OrderBookSnapshot>> watchOrderBook(
    String symbol, {
    int depth = 15,
  }) {
    final exchangeSymbol =
        BinanceSymbolMapper.toExchangeSymbol(symbol).toLowerCase();
    final streamName = '$exchangeSymbol@depth@100ms';

    return Stream<Result<OrderBookSnapshot>>.multi((subscriber) {
      final bufferedEvents = <Map<String, dynamic>>[];
      var snapshotLoaded = false;
      var lastUpdateId = 0;
      final bids = SplayTreeMap<double, double>((a, b) => b.compareTo(a));
      final asks = SplayTreeMap<double, double>();
      var isCancelled = false;

      void emitSnapshot() {
        if (isCancelled || bids.isEmpty || asks.isEmpty) return;
        subscriber.add(
          Success<OrderBookSnapshot>(
            _buildDomainSnapshot(
              symbol: symbol,
              bids: bids,
              asks: asks,
              depth: depth,
            ),
          ),
        );
      }

      late Future<void> Function() loadInitialSnapshot;
      late final StreamSubscription<Map<String, dynamic>> wsSub;

      void applyDiff(Map<String, dynamic> event) {
        final u = JsonParsers.parseInt(event['u']);
        final firstU = JsonParsers.parseInt(event['U']);
        if (u <= lastUpdateId) return;

        // If a sequence gap is detected after initial sync, re-fetch snapshot.
        if (lastUpdateId > 0 && firstU > lastUpdateId + 1) {
          snapshotLoaded = false;
          unawaited(loadInitialSnapshot());
          return;
        }

        _applyLevels(bids, event['b']);
        _applyLevels(asks, event['a']);
        lastUpdateId = u;
        emitSnapshot();
      }

      loadInitialSnapshot = () async {
        final restResult = await fetchSnapshot(symbol, limit: 20);
        if (isCancelled) return;

        restResult.fold(
          onFailure: (failure) {
            subscriber.add(FailureResult<OrderBookSnapshot>(failure));
          },
          onSuccess: (rest) {
            bids
              ..clear()
              ..addAll(rest.bids);
            asks
              ..clear()
              ..addAll(rest.asks);
            lastUpdateId = rest.lastUpdateId;
            snapshotLoaded = true;

            emitSnapshot();

            for (final buffered in bufferedEvents) {
              final u = JsonParsers.parseInt(buffered['u']);
              final firstU = JsonParsers.parseInt(buffered['U']);
              if (u <= lastUpdateId) continue;
              if (firstU <= lastUpdateId + 1 && u >= lastUpdateId + 1) {
                _applyLevels(bids, buffered['b']);
                _applyLevels(asks, buffered['a']);
                lastUpdateId = u;
              } else if (firstU > lastUpdateId) {
                applyDiff(buffered);
              }
            }
            bufferedEvents.clear();
            emitSnapshot();
          },
        );
      };

      wsSub = _wsClient.streamFor(streamName).listen(
        (event) {
          if (!snapshotLoaded) {
            bufferedEvents.add(event);
            return;
          }
          applyDiff(event);
        },
        onError: (Object error, StackTrace stackTrace) {
          // Reconnection is handled internally by BinanceWsClient.
        },
      );

      unawaited(loadInitialSnapshot());

      subscriber.onCancel = () async {
        isCancelled = true;
        await wsSub.cancel();
      };
    });
  }

  DepthRestSnapshot _decodeRestSnapshot(dynamic raw) {
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('Expected JSON object from /depth');
    }

    final lastUpdateId = JsonParsers.parseInt(raw['lastUpdateId']);
    final bids = <double, double>{};
    final asks = <double, double>{};

    _applyLevels(bids, raw['bids']);
    _applyLevels(asks, raw['asks']);

    return DepthRestSnapshot(
      lastUpdateId: lastUpdateId,
      bids: bids,
      asks: asks,
    );
  }

  void _applyLevels(Map<double, double> book, Object? rawLevels) {
    if (rawLevels is! List) return;
    for (final entry in rawLevels) {
      if (entry is! List || entry.length < 2) continue;
      final price = JsonParsers.tryParseDouble(entry[0]);
      final qty = JsonParsers.tryParseDouble(entry[1]);
      if (price == null || qty == null || price <= 0) continue;

      if (qty == 0.0) {
        book.remove(price);
      } else {
        book[price] = qty;
      }
    }
  }

  OrderBookSnapshot _buildDomainSnapshot({
    required String symbol,
    required SplayTreeMap<double, double> bids,
    required SplayTreeMap<double, double> asks,
    required int depth,
  }) {
    final topBids = bids.entries.take(depth).toList(growable: false);
    final topAsks = asks.entries.take(depth).toList(growable: false);

    final bidLevels = _buildCumulativeLevels(topBids);
    final askLevels = _buildCumulativeLevels(topAsks);

    final bestBid = bidLevels.first.price;
    final bestAsk = askLevels.first.price;
    final markPrice = (bestBid + bestAsk) / 2;
    final spread = max(0.0, bestAsk - bestBid);
    final spreadPercent = markPrice > 0 ? (spread / markPrice) * 100 : 0.0;

    return OrderBookSnapshot(
      symbol: symbol,
      markPrice: markPrice,
      bids: bidLevels,
      asks: askLevels,
      spread: spread,
      spreadPercent: spreadPercent,
      updatedAt: DateTime.now(),
    );
  }

  List<OrderBookLevel> _buildCumulativeLevels(
    List<MapEntry<double, double>> entries,
  ) {
    var runningTotal = 0.0;
    final totals = <double>[];

    for (final entry in entries) {
      runningTotal += entry.value;
      totals.add(runningTotal);
    }

    final maxTotal = totals.isEmpty ? 1.0 : totals.last;
    return List<OrderBookLevel>.generate(entries.length, (index) {
      final entry = entries[index];
      final total = totals[index];
      return OrderBookLevel(
        price: entry.key,
        size: entry.value,
        total: total,
        depthRatio: maxTotal > 0 ? (total / maxTotal).clamp(0.05, 1.0) : 0.0,
      );
    });
  }
}
