import 'dart:math';

import 'package:pulsetrade/core/error/app_failure.dart';
import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/markets/data/datasources/simulated_market_data_source.dart';
import 'package:pulsetrade/features/order_book/data/datasources/order_book_data_source.dart';
import 'package:pulsetrade/features/order_book/domain/entities/order_book_entities.dart';

/// Generates synchronized live order book snapshots anchored to the active
/// pair's mark price from [SimulatedMarketDataSource].
class SimulatedOrderBookDataSource implements OrderBookDataSource {
  SimulatedOrderBookDataSource(
    this._marketDataSource, {
    Random? random,
  }) : _random = random ?? Random(1337);

  final SimulatedMarketDataSource _marketDataSource;
  final Random _random;

  @override
  Stream<Result<OrderBookSnapshot>> watchOrderBook(
    String symbol, {
    int depth = 15,
  }) async* {
    try {
      await for (final markets in _marketDataSource.watchRawMarkets()) {
        final pair = markets.firstWhere(
          (m) => m.symbol == symbol,
          orElse: () => throw StateError('Unknown market symbol: $symbol'),
        );
        yield Success<OrderBookSnapshot>(
          _buildSnapshot(pair.symbol, pair.price, depth),
        );
      }
    } on StateError catch (e) {
      yield FailureResult<OrderBookSnapshot>(
        NotFoundFailure(message: e.message, cause: e),
      );
    } catch (e) {
      yield FailureResult<OrderBookSnapshot>(
        NetworkFailure(
          message: 'Order book stream interrupted for $symbol.',
          cause: e,
        ),
      );
    }
  }

  OrderBookSnapshot _buildSnapshot(String symbol, double markPrice, int depth) {
    final tickStep = _tickSize(markPrice);
    final rawBids = <(double price, double size)>[];
    final rawAsks = <(double price, double size)>[];

    for (var i = 0; i < depth; i++) {
      final levelOffset = (i + 1) * tickStep;
      final bidPrice = max(0.00001, markPrice - levelOffset);
      final askPrice = markPrice + levelOffset;

      final sizeScale = markPrice >= 10000
          ? 0.35
          : markPrice >= 100
              ? 4.0
              : 180.0;
      final bidSize = (0.25 + _random.nextDouble() * 2.4) * sizeScale;
      final askSize = (0.25 + _random.nextDouble() * 2.4) * sizeScale;

      rawBids.add((bidPrice, bidSize));
      rawAsks.add((askPrice, askSize));
    }

    final bids = _buildCumulativeLevels(rawBids);
    final asks = _buildCumulativeLevels(rawAsks);

    final bestBid = bids.first.price;
    final bestAsk = asks.first.price;
    final spread = max(0.0, bestAsk - bestBid);
    final spreadPercent = markPrice > 0 ? (spread / markPrice) * 100 : 0.0;

    return OrderBookSnapshot(
      symbol: symbol,
      markPrice: markPrice,
      bids: bids,
      asks: asks,
      spread: spread,
      spreadPercent: spreadPercent,
      updatedAt: DateTime.now(),
    );
  }

  List<OrderBookLevel> _buildCumulativeLevels(List<(double, double)> raw) {
    var runningTotal = 0.0;
    final totals = <double>[];

    for (final entry in raw) {
      runningTotal += entry.$2;
      totals.add(runningTotal);
    }

    final maxTotal = totals.isEmpty ? 1.0 : totals.last;
    return List<OrderBookLevel>.generate(raw.length, (index) {
      final (price, size) = raw[index];
      final total = totals[index];
      return OrderBookLevel(
        price: price,
        size: size,
        total: total,
        depthRatio: maxTotal > 0 ? (total / maxTotal).clamp(0.05, 1.0) : 0.0,
      );
    });
  }

  double _tickSize(double price) {
    if (price >= 10000) return 4.50;
    if (price >= 1000) return 0.65;
    if (price >= 100) return 0.08;
    if (price >= 10) return 0.015;
    if (price >= 1) return 0.0025;
    return 0.0004;
  }
}
