import 'dart:async';
import 'dart:math';

import 'package:pulsetrade/core/error/app_failure.dart';
import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/features/markets/data/datasources/markets_data_source.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';

/// Simulated live market feed generating realistic crypto ticker updates
/// and timeframe price series without external network dependencies.
class SimulatedMarketDataSource implements MarketsDataSource {
  SimulatedMarketDataSource({Random? random}) : _random = random ?? Random(42) {
    _markets = List<MarketPair>.of(_seedMarkets);
  }

  final Random _random;
  late List<MarketPair> _markets;
  Timer? _timer;
  int _activeListeners = 0;
  final StreamController<List<MarketPair>> _controller =
      StreamController<List<MarketPair>>.broadcast();

  static const List<MarketPair> _seedMarkets = [
    MarketPair(
      symbol: 'BTC-USDT',
      baseAsset: 'BTC',
      quoteAsset: 'USDT',
      name: 'Bitcoin',
      price: 94280.50,
      change24hPercent: 3.42,
      high24h: 95120.00,
      low24h: 90840.00,
      volume24hUsd: 28450000000,
      sparkline: [91200, 91850, 91620, 92400, 93100, 92950, 93840, 94280.5],
    ),
    MarketPair(
      symbol: 'ETH-USDT',
      baseAsset: 'ETH',
      quoteAsset: 'USDT',
      name: 'Ethereum',
      price: 3428.75,
      change24hPercent: 2.18,
      high24h: 3480.00,
      low24h: 3320.50,
      volume24hUsd: 14620000000,
      sparkline: [3330, 3355, 3340, 3380, 3395, 3412, 3405, 3428.75],
    ),
    MarketPair(
      symbol: 'SOL-USDT',
      baseAsset: 'SOL',
      quoteAsset: 'USDT',
      name: 'Solana',
      price: 214.64,
      change24hPercent: 6.85,
      high24h: 218.90,
      low24h: 198.40,
      volume24hUsd: 4920000000,
      sparkline: [199.5, 202.1, 204.8, 203.9, 208.2, 211.0, 212.5, 214.64],
    ),
    MarketPair(
      symbol: 'BNB-USDT',
      baseAsset: 'BNB',
      quoteAsset: 'USDT',
      name: 'BNB',
      price: 684.30,
      change24hPercent: 1.94,
      high24h: 692.10,
      low24h: 668.50,
      volume24hUsd: 2340000000,
      sparkline: [671.0, 674.5, 673.2, 678.0, 679.8, 681.2, 682.9, 684.30],
    ),
    MarketPair(
      symbol: 'AVAX-USDT',
      baseAsset: 'AVAX',
      quoteAsset: 'USDT',
      name: 'Avalanche',
      price: 42.18,
      change24hPercent: -1.64,
      high24h: 43.85,
      low24h: 41.40,
      volume24hUsd: 685000000,
      sparkline: [43.4, 43.1, 42.9, 42.6, 42.8, 42.4, 42.3, 42.18],
    ),
    MarketPair(
      symbol: 'LINK-USDT',
      baseAsset: 'LINK',
      quoteAsset: 'USDT',
      name: 'Chainlink',
      price: 23.46,
      change24hPercent: 4.12,
      high24h: 23.95,
      low24h: 22.10,
      volume24hUsd: 890000000,
      sparkline: [22.3, 22.5, 22.4, 22.9, 23.1, 23.0, 23.3, 23.46],
    ),
    MarketPair(
      symbol: 'ARB-USDT',
      baseAsset: 'ARB',
      quoteAsset: 'USDT',
      name: 'Arbitrum',
      price: 1.084,
      change24hPercent: -2.95,
      high24h: 1.142,
      low24h: 1.062,
      volume24hUsd: 412000000,
      sparkline: [1.13, 1.12, 1.11, 1.105, 1.098, 1.095, 1.089, 1.084],
    ),
    MarketPair(
      symbol: 'SUI-USDT',
      baseAsset: 'SUI',
      quoteAsset: 'USDT',
      name: 'Sui',
      price: 3.842,
      change24hPercent: 8.24,
      high24h: 3.920,
      low24h: 3.480,
      volume24hUsd: 1380000000,
      sparkline: [3.51, 3.58, 3.62, 3.60, 3.69, 3.74, 3.80, 3.842],
    ),
    MarketPair(
      symbol: 'DOGE-USDT',
      baseAsset: 'DOGE',
      quoteAsset: 'USDT',
      name: 'Dogecoin',
      price: 0.3842,
      change24hPercent: -0.82,
      high24h: 0.3960,
      low24h: 0.3765,
      volume24hUsd: 2150000000,
      sparkline: [0.391, 0.389, 0.387, 0.388, 0.386, 0.385, 0.3845, 0.3842],
    ),
  ];

  List<MarketPair> get currentMarkets => List<MarketPair>.unmodifiable(_markets);

  MarketPair? findPair(String symbol) {
    for (final pair in _markets) {
      if (pair.symbol == symbol) return pair;
    }
    return null;
  }

  @override
  Future<Result<List<MarketPair>>> fetchMarkets() async {
    return Success<List<MarketPair>>(currentMarkets);
  }

  Stream<List<MarketPair>> watchRawMarkets() {
    return Stream<List<MarketPair>>.multi((subscriber) {
      _activeListeners++;
      _ensureTickerRunning();
      subscriber.add(currentMarkets);
      final sub = _controller.stream.listen(
        subscriber.add,
        onError: subscriber.addError,
      );
      subscriber.onCancel = () async {
        await sub.cancel();
        _activeListeners = max(0, _activeListeners - 1);
        if (_activeListeners == 0) {
          _timer?.cancel();
          _timer = null;
        }
      };
    });
  }

  @override
  Stream<Result<List<MarketPair>>> watchMarkets() {
    return watchRawMarkets().map<Result<List<MarketPair>>>(
      Success<List<MarketPair>>.new,
    );
  }

  @override
  Future<Result<List<PricePoint>>> fetchPriceSeries({
    required String symbol,
    required MarketTimeframe timeframe,
  }) async {
    try {
      return Success<List<PricePoint>>(
        getPriceSeries(symbol: symbol, timeframe: timeframe),
      );
    } on StateError catch (e) {
      return FailureResult<List<PricePoint>>(
        NotFoundFailure(message: e.message, cause: e),
      );
    }
  }

  @override
  Stream<Result<List<PricePoint>>> watchPriceSeries({
    required String symbol,
    required MarketTimeframe timeframe,
  }) async* {
    final initial = await fetchPriceSeries(
      symbol: symbol,
      timeframe: timeframe,
    );
    yield initial;
    if (initial.isFailure) return;

    final baseSeries = List<PricePoint>.of(initial.valueOrNull ?? const []);
    await for (final markets in watchRawMarkets()) {
      final pair = markets.cast<MarketPair?>().firstWhere(
            (m) => m?.symbol == symbol,
            orElse: () => null,
          );
      if (pair == null || baseSeries.isEmpty) continue;
      final last = baseSeries.last;
      baseSeries[baseSeries.length - 1] = last.copyWith(price: pair.price);
      yield Success<List<PricePoint>>(List<PricePoint>.unmodifiable(baseSeries));
    }
  }

  List<PricePoint> getPriceSeries({
    required String symbol,
    required MarketTimeframe timeframe,
  }) {
    final pair = findPair(symbol);
    if (pair == null) {
      throw StateError('Unknown market symbol: $symbol');
    }

    const pointCount = 36;
    final now = DateTime.now();
    final step = switch (timeframe) {
      MarketTimeframe.m1 => const Duration(minutes: 1),
      MarketTimeframe.m15 => const Duration(minutes: 15),
      MarketTimeframe.h1 => const Duration(hours: 1),
      MarketTimeframe.d1 => const Duration(days: 1),
    };

    final volatility = switch (timeframe) {
      MarketTimeframe.m1 => 0.0022,
      MarketTimeframe.m15 => 0.0075,
      MarketTimeframe.h1 => 0.013,
      MarketTimeframe.d1 => 0.036,
    };

    // Deterministic per-symbol & per-timeframe curve ending at the current price.
    final seed = symbol.hashCode ^ timeframe.index * 997;
    final rng = Random(seed);
    final prices = List<double>.filled(pointCount, pair.price);
    var cursor = pair.price;

    for (var i = pointCount - 2; i >= 0; i--) {
      final drift = pair.isBullish ? -0.08 : 0.08;
      final deltaRatio = (rng.nextDouble() - 0.5 + drift) * volatility;
      cursor = max(pair.price * 0.65, cursor * (1 - deltaRatio));
      prices[i] = cursor;
    }

    return List<PricePoint>.generate(pointCount, (i) {
      final offset = step * (pointCount - 1 - i);
      return PricePoint(
        index: i,
        timestamp: now.subtract(offset),
        price: prices[i],
      );
    });
  }

  void _ensureTickerRunning() {
    if (_timer != null) return;
    _timer = Timer.periodic(const Duration(milliseconds: 900), (_) {
      _tick();
    });
  }

  void _tick() {
    _markets = _markets.map((pair) {
      // Micro-tick around +/- 0.18%
      final deltaPct = (_random.nextDouble() - 0.495) * 0.36;
      final nextPrice = max(0.0001, pair.price * (1 + deltaPct / 100));
      final nextChange = (pair.change24hPercent + deltaPct).clamp(-45.0, 95.0);
      final nextHigh = max(pair.high24h, nextPrice);
      final nextLow = min(pair.low24h, nextPrice);
      final nextVolume = pair.volume24hUsd + (_random.nextDouble() * 450000);
      final nextSparkline = [
        ...pair.sparkline.skip(1),
        nextPrice,
      ];

      return pair.copyWith(
        price: nextPrice,
        change24hPercent: nextChange,
        high24h: nextHigh,
        low24h: nextLow,
        volume24hUsd: nextVolume,
        sparkline: nextSparkline,
      );
    }).toList(growable: false);

    if (!_controller.isClosed) {
      _controller.add(currentMarkets);
    }
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    _controller.close();
  }
}
