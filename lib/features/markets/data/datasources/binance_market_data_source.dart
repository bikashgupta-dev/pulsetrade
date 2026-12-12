import 'dart:async';
import 'dart:convert';

import 'package:pulsetrade/core/error/app_failure.dart';
import 'package:pulsetrade/core/network/binance_api_client.dart';
import 'package:pulsetrade/core/network/binance_ws_client.dart';
import 'package:pulsetrade/core/result/result.dart';
import 'package:pulsetrade/core/utils/json_parsers.dart';
import 'package:pulsetrade/features/markets/data/datasources/markets_data_source.dart';
import 'package:pulsetrade/features/markets/data/models/binance_symbol_mapper.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';

/// Live Binance Spot REST + WebSocket market data source.
class BinanceMarketDataSource implements MarketsDataSource {
  BinanceMarketDataSource({
    required BinanceApiClient apiClient,
    required BinanceWsClient wsClient,
    List<String> symbols = BinanceSymbolMapper.defaultExchangeSymbols,
  })  : _apiClient = apiClient,
        _wsClient = wsClient,
        _symbols = List<String>.unmodifiable(symbols);

  final BinanceApiClient _apiClient;
  final BinanceWsClient _wsClient;
  final List<String> _symbols;

  final Map<String, MarketPair> _tickerCache = {};

  @override
  Future<Result<List<MarketPair>>> fetchMarkets() async {
    final result = await _apiClient.get<List<MarketPair>>(
      '/ticker/24hr',
      queryParameters: {
        'symbols': jsonEncode(_symbols),
      },
      decoder: _decodeTickerList,
    );

    return result.map((pairs) {
      for (final pair in pairs) {
        _tickerCache[pair.symbol] = pair;
      }
      return _orderedMarkets();
    });
  }

  @override
  Stream<Result<List<MarketPair>>> watchMarkets() async* {
    final initial = await fetchMarkets();
    yield initial;

    final streams = _symbols
        .map((sym) => '${sym.toLowerCase()}@ticker')
        .toList(growable: false);

    await for (final msg in _wsClient.subscribe(streams)) {
      final updated = _applyTickerUpdate(msg.data);
      if (updated != null) {
        yield Success<List<MarketPair>>(_orderedMarkets());
      }
    }
  }

  @override
  Future<Result<List<PricePoint>>> fetchPriceSeries({
    required String symbol,
    required MarketTimeframe timeframe,
  }) {
    final exchangeSymbol = BinanceSymbolMapper.toExchangeSymbol(symbol);
    return _apiClient.get<List<PricePoint>>(
      '/klines',
      queryParameters: {
        'symbol': exchangeSymbol,
        'interval': timeframe.label,
        'limit': 100,
      },
      decoder: _decodeKlines,
    );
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

    final series = List<PricePoint>.of(initial.valueOrNull ?? const []);
    final exchangeSymbol =
        BinanceSymbolMapper.toExchangeSymbol(symbol).toLowerCase();
    final streamName = '$exchangeSymbol@kline_${timeframe.label}';

    await for (final payload in _wsClient.streamFor(streamName)) {
      final kline = payload['k'];
      if (kline is! Map<String, dynamic>) continue;

      final openTimeMs = JsonParsers.parseInt(kline['t']);
      final openTime = DateTime.fromMillisecondsSinceEpoch(openTimeMs);
      final open = JsonParsers.tryParseDouble(kline['o']);
      final high = JsonParsers.tryParseDouble(kline['h']);
      final low = JsonParsers.tryParseDouble(kline['l']);
      final close = JsonParsers.tryParseDouble(kline['c']);
      final volume = JsonParsers.tryParseDouble(kline['v']);

      if (close == null) continue;

      if (series.isEmpty) {
        series.add(
          PricePoint(
            index: 0,
            timestamp: openTime,
            price: close,
            open: open,
            high: high,
            low: low,
            volume: volume,
          ),
        );
      } else {
        final last = series.last;
        if (last.timestamp.millisecondsSinceEpoch == openTimeMs) {
          series[series.length - 1] = last.copyWith(
            price: close,
            open: open,
            high: high,
            low: low,
            volume: volume,
          );
        } else if (openTimeMs > last.timestamp.millisecondsSinceEpoch) {
          series.add(
            PricePoint(
              index: last.index + 1,
              timestamp: openTime,
              price: close,
              open: open,
              high: high,
              low: low,
              volume: volume,
            ),
          );
          if (series.length > 100) {
            series.removeAt(0);
            for (var i = 0; i < series.length; i++) {
              series[i] = series[i].copyWith(index: i);
            }
          }
        }
      }

      yield Success<List<PricePoint>>(List<PricePoint>.unmodifiable(series));
    }
  }

  List<MarketPair> _decodeTickerList(dynamic raw) {
    if (raw is! List) {
      throw const FormatException('Expected JSON array from /ticker/24hr');
    }

    final pairs = <MarketPair>[];
    for (final entry in raw) {
      if (entry is! Map<String, dynamic>) continue;
      final exchangeSymbol = entry['symbol']?.toString() ?? '';
      if (exchangeSymbol.isEmpty) continue;

      final meta = BinanceSymbolMapper.splitSymbol(exchangeSymbol);
      final canonical = '${meta.base}-${meta.quote}';
      final lastPrice = JsonParsers.parseDouble(entry['lastPrice']);
      final changePct = JsonParsers.parseDouble(entry['priceChangePercent']);
      final high = JsonParsers.parseDouble(
        entry['highPrice'],
        fallback: lastPrice,
      );
      final low = JsonParsers.parseDouble(
        entry['lowPrice'],
        fallback: lastPrice,
      );
      final quoteVol = JsonParsers.parseDouble(entry['quoteVolume']);

      final existing = _tickerCache[canonical];
      final sparkline = _nextSparkline(existing?.sparkline, lastPrice);

      pairs.add(
        MarketPair(
          symbol: canonical,
          baseAsset: meta.base,
          quoteAsset: meta.quote,
          name: meta.name,
          price: lastPrice,
          change24hPercent: changePct,
          high24h: high,
          low24h: low,
          volume24hUsd: quoteVol,
          sparkline: sparkline,
        ),
      );
    }
    return pairs;
  }

  MarketPair? _applyTickerUpdate(Map<String, dynamic> data) {
    final exchangeSymbol = data['s']?.toString();
    if (exchangeSymbol == null || exchangeSymbol.isEmpty) return null;

    final meta = BinanceSymbolMapper.splitSymbol(exchangeSymbol);
    final canonical = '${meta.base}-${meta.quote}';
    final existing = _tickerCache[canonical];

    final lastPrice = JsonParsers.tryParseDouble(data['c']);
    if (lastPrice == null) return null;

    final changePct = JsonParsers.parseDouble(
      data['P'],
      fallback: existing?.change24hPercent ?? 0.0,
    );
    final high = JsonParsers.parseDouble(
      data['h'],
      fallback: existing?.high24h ?? lastPrice,
    );
    final low = JsonParsers.parseDouble(
      data['l'],
      fallback: existing?.low24h ?? lastPrice,
    );
    final quoteVol = JsonParsers.parseDouble(
      data['q'],
      fallback: existing?.volume24hUsd ?? 0.0,
    );

    final updated = MarketPair(
      symbol: canonical,
      baseAsset: meta.base,
      quoteAsset: meta.quote,
      name: meta.name,
      price: lastPrice,
      change24hPercent: changePct,
      high24h: high,
      low24h: low,
      volume24hUsd: quoteVol,
      sparkline: _nextSparkline(existing?.sparkline, lastPrice),
    );
    _tickerCache[canonical] = updated;
    return updated;
  }

  List<PricePoint> _decodeKlines(dynamic raw) {
    if (raw is! List) {
      throw const FormatException('Expected JSON array from /klines');
    }

    final points = <PricePoint>[];
    for (var i = 0; i < raw.length; i++) {
      final row = raw[i];
      if (row is! List || row.length < 6) continue;

      final openTimeMs = JsonParsers.parseInt(row[0]);
      final open = JsonParsers.tryParseDouble(row[1]);
      final high = JsonParsers.tryParseDouble(row[2]);
      final low = JsonParsers.tryParseDouble(row[3]);
      final close = JsonParsers.tryParseDouble(row[4]);
      final volume = JsonParsers.tryParseDouble(row[5]);
      if (close == null) continue;

      points.add(
        PricePoint(
          index: points.length,
          timestamp: DateTime.fromMillisecondsSinceEpoch(openTimeMs),
          price: close,
          open: open,
          high: high,
          low: low,
          volume: volume,
        ),
      );
    }

    if (points.isEmpty && raw.isNotEmpty) {
      throw const FormatException('Unable to parse kline candles');
    }
    return List<PricePoint>.unmodifiable(points);
  }

  List<double> _nextSparkline(List<double>? current, double nextPrice) {
    if (current == null || current.isEmpty) {
      return List<double>.filled(8, nextPrice);
    }
    if (current.length < 8) {
      return [...current, nextPrice];
    }
    return [...current.skip(1), nextPrice];
  }

  List<MarketPair> _orderedMarkets() {
    final ordered = <MarketPair>[];
    for (final exchangeSym in _symbols) {
      final canonical = BinanceSymbolMapper.toCanonicalSymbol(exchangeSym);
      final pair = _tickerCache[canonical];
      if (pair != null) ordered.add(pair);
    }
    if (ordered.isEmpty) {
      throw const NetworkFailure(message: 'No Binance tickers available.');
    }
    return List<MarketPair>.unmodifiable(ordered);
  }
}
