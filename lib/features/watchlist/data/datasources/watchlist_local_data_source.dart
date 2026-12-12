import 'package:hive_flutter/hive_flutter.dart';
import 'package:pulsetrade/features/watchlist/domain/entities/price_alert.dart';

/// Local persistence backed by Hive boxes for saved pairs and price alerts.
class WatchlistLocalDataSource {
  WatchlistLocalDataSource({
    required Box<dynamic> watchlistBox,
    required Box<dynamic> alertsBox,
  })  : _watchlistBox = watchlistBox,
        _alertsBox = alertsBox;

  static const String watchlistBoxName = 'watchlist_box';
  static const String alertsBoxName = 'alerts_box';
  static const String _pairsKey = 'saved_pairs';

  static const List<String> _defaultPairs = [
    'BTC-USDT',
    'ETH-USDT',
    'SOL-USDT',
  ];

  final Box<dynamic> _watchlistBox;
  final Box<dynamic> _alertsBox;

  Future<List<String>> getSavedPairSymbols() async {
    if (!_watchlistBox.containsKey(_pairsKey)) {
      await _watchlistBox.put(_pairsKey, _defaultPairs);
      return List<String>.of(_defaultPairs);
    }
    final raw = _watchlistBox.get(_pairsKey) as List<dynamic>? ?? const [];
    return raw.map((e) => e.toString()).toList(growable: false);
  }

  Future<List<String>> toggleSavedPair(String symbol) async {
    final current = List<String>.of(await getSavedPairSymbols());
    if (current.contains(symbol)) {
      current.remove(symbol);
    } else {
      current.add(symbol);
    }
    await _watchlistBox.put(_pairsKey, current);
    return List<String>.unmodifiable(current);
  }

  Future<List<PriceAlert>> getAlerts() async {
    if (_alertsBox.isEmpty && !_watchlistBox.containsKey('alerts_seeded')) {
      final seed = PriceAlert(
        id: 'seed-btc-96000',
        pairSymbol: 'BTC-USDT',
        targetPrice: 96000.0,
        condition: AlertCondition.above,
        isActive: true,
        createdAt: DateTime.now(),
      );
      await _alertsBox.put(seed.id, seed.toJson());
      await _watchlistBox.put('alerts_seeded', true);
    }

    final alerts = _alertsBox.values
        .whereType<Map<dynamic, dynamic>>()
        .map(PriceAlert.fromJson)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return List<PriceAlert>.unmodifiable(alerts);
  }

  Future<List<PriceAlert>> createAlert(PriceAlert alert) async {
    await _alertsBox.put(alert.id, alert.toJson());
    return getAlerts();
  }

  Future<List<PriceAlert>> toggleAlert(String id) async {
    final raw = _alertsBox.get(id);
    if (raw is! Map<dynamic, dynamic>) {
      throw StateError('Price alert not found: $id');
    }
    final alert = PriceAlert.fromJson(raw);
    await _alertsBox.put(
      id,
      alert.copyWith(isActive: !alert.isActive).toJson(),
    );
    return getAlerts();
  }

  Future<List<PriceAlert>> deleteAlert(String id) async {
    await _alertsBox.delete(id);
    return getAlerts();
  }
}
