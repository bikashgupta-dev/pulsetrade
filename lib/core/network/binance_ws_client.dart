import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:web_socket_channel/web_socket_channel.dart';

typedef WebSocketChannelFactory = WebSocketChannel Function(Uri uri);

/// Connection lifecycle states for [BinanceWsClient].
enum WsConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
}

/// Envelope decoded from Binance combined WebSocket messages
/// (`{"stream": "...", "data": {...}}`).
class BinanceWsMessage {
  const BinanceWsMessage({
    required this.stream,
    required this.data,
  });

  final String stream;
  final Map<String, dynamic> data;
}

/// Reusable, platform-agnostic (`kIsWeb`-safe) WebSocket client for Binance
/// combined Spot streams (`wss://stream.binance.com:9443/stream`) with
/// reference-counted subscriptions and exponential backoff reconnection.
class BinanceWsClient {
  BinanceWsClient({
    Uri? endpoint,
    WebSocketChannelFactory? channelFactory,
    Duration initialBackoff = const Duration(seconds: 1),
    Duration maxBackoff = const Duration(seconds: 30),
  })  : _endpoint = endpoint ?? Uri.parse(defaultEndpoint),
        _channelFactory = channelFactory ?? WebSocketChannel.connect,
        _initialBackoff = initialBackoff,
        _maxBackoff = maxBackoff;

  static const String defaultEndpoint =
      'wss://stream.binance.com:9443/stream';

  final Uri _endpoint;
  final WebSocketChannelFactory _channelFactory;
  final Duration _initialBackoff;
  final Duration _maxBackoff;

  final Map<String, int> _streamRefCounts = {};
  final StreamController<BinanceWsMessage> _messageController =
      StreamController<BinanceWsMessage>.broadcast();
  final StreamController<WsConnectionState> _stateController =
      StreamController<WsConnectionState>.broadcast();

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _channelSubscription;
  Timer? _reconnectTimer;
  Future<void>? _connectInFlight;
  WsConnectionState _currentState = WsConnectionState.disconnected;

  int _requestId = 1;
  int _reconnectAttempt = 0;
  bool _isDisposed = false;

  WsConnectionState get currentConnectionState => _currentState;

  Stream<WsConnectionState> get connectionState => _stateController.stream;

  /// Subscribes to a single combined stream (e.g. `btcusdt@ticker`) and
  /// emits its decoded `data` payload whenever messages arrive.
  Stream<Map<String, dynamic>> streamFor(String streamName) {
    return subscribe([streamName])
        .where((msg) => msg.stream == streamName)
        .map((msg) => msg.data);
  }

  /// Subscribes to one or more Binance streams (e.g. `['btcusdt@ticker']`)
  /// using `SUBSCRIBE` / `UNSUBSCRIBE` reference counting.
  Stream<BinanceWsMessage> subscribe(List<String> streams) {
    final normalized = streams
        .map((s) => s.trim().toLowerCase())
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList(growable: false);

    return Stream<BinanceWsMessage>.multi((subscriber) {
      if (_isDisposed) {
        subscriber.close();
        return;
      }

      final newlyAdded = <String>[];
      for (final stream in normalized) {
        final count = _streamRefCounts[stream] ?? 0;
        _streamRefCounts[stream] = count + 1;
        if (count == 0) {
          newlyAdded.add(stream);
        }
      }

      final msgSub = _messageController.stream
          .where((msg) => normalized.contains(msg.stream))
          .listen(
            subscriber.add,
            onError: subscriber.addError,
          );

      if (newlyAdded.isNotEmpty) {
        unawaited(_ensureConnectedAndSubscribe(newlyAdded));
      } else if (_streamRefCounts.isNotEmpty &&
          _currentState == WsConnectionState.disconnected) {
        unawaited(_ensureConnectedAndSubscribe(const []));
      }

      subscriber.onCancel = () async {
        await msgSub.cancel();
        final toUnsubscribe = <String>[];
        for (final stream in normalized) {
          final count = _streamRefCounts[stream] ?? 0;
          if (count <= 1) {
            _streamRefCounts.remove(stream);
            if (count == 1) {
              toUnsubscribe.add(stream);
            }
          } else {
            _streamRefCounts[stream] = count - 1;
          }
        }
        if (toUnsubscribe.isNotEmpty) {
          await _sendControlFrame('UNSUBSCRIBE', toUnsubscribe);
        }
        if (_streamRefCounts.isEmpty) {
          await _closeChannel();
        }
      };
    });
  }

  Future<void> _ensureConnectedAndSubscribe(List<String> newStreams) async {
    if (_isDisposed) return;

    final wasConnected = _currentState == WsConnectionState.connected;
    await _connect();
    if (_isDisposed || _currentState != WsConnectionState.connected) return;

    // Initial connection inside _connect() already sends SUBSCRIBE for every
    // active stream; only incremental additions need an explicit control frame.
    if (wasConnected && newStreams.isNotEmpty) {
      await _sendControlFrame('SUBSCRIBE', newStreams);
    }
  }

  Future<void> _connect() async {
    if (_isDisposed || _currentState == WsConnectionState.connected) return;
    if (_connectInFlight != null) {
      await _connectInFlight;
      return;
    }

    final completer = Completer<void>();
    _connectInFlight = completer.future;

    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _setState(
      _reconnectAttempt > 0
          ? WsConnectionState.reconnecting
          : WsConnectionState.connecting,
    );

    try {
      await _channelSubscription?.cancel();
      _channelSubscription = null;
      await _channel?.sink.close();
      _channel = null;

      final channel = _channelFactory(_endpoint);
      _channel = channel;

      // Wait until the WebSocket handshake completes before sending frames.
      await channel.ready;

      if (_isDisposed) {
        await channel.sink.close();
        return;
      }

      _reconnectAttempt = 0;
      _setState(WsConnectionState.connected);

      _channelSubscription = channel.stream.listen(
        _handleRawMessage,
        onError: (Object error, StackTrace stackTrace) {
          _handleDisconnect();
        },
        onDone: _handleDisconnect,
        cancelOnError: false,
      );

      final activeStreams = _streamRefCounts.keys.toList(growable: false);
      if (activeStreams.isNotEmpty) {
        await _sendControlFrame('SUBSCRIBE', activeStreams);
      }
    } catch (_) {
      _scheduleReconnect();
    } finally {
      if (!completer.isCompleted) {
        completer.complete();
      }
      _connectInFlight = null;
    }
  }

  void _handleRawMessage(dynamic raw) {
    if (raw is! String) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;

      final stream = decoded['stream'];
      final data = decoded['data'];
      if (stream is String && data is Map<String, dynamic>) {
        if (!_messageController.isClosed) {
          _messageController.add(
            BinanceWsMessage(
              stream: stream.toLowerCase(),
              data: data,
            ),
          );
        }
      }
    } catch (_) {
      // Ignore malformed frames or subscription control acknowledgements.
    }
  }

  void _handleDisconnect() {
    if (_isDisposed) return;
    if (_streamRefCounts.isEmpty) {
      _setState(WsConnectionState.disconnected);
      return;
    }
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_isDisposed || _streamRefCounts.isEmpty) {
      _setState(WsConnectionState.disconnected);
      return;
    }
    if (_reconnectTimer?.isActive ?? false) return;

    final multiplier = pow(2, min(_reconnectAttempt, 10)).toInt();
    final delayMs = min(
      _initialBackoff.inMilliseconds * multiplier,
      _maxBackoff.inMilliseconds,
    );
    _reconnectAttempt++;
    _setState(WsConnectionState.reconnecting);

    _reconnectTimer = Timer(Duration(milliseconds: delayMs), () {
      if (_isDisposed || _streamRefCounts.isEmpty) return;
      unawaited(_connect());
    });
  }

  Future<void> _sendControlFrame(String method, List<String> params) async {
    if (_isDisposed || params.isEmpty) return;
    final channel = _channel;
    if (channel == null || _currentState != WsConnectionState.connected) return;

    try {
      await channel.ready;
      channel.sink.add(
        jsonEncode({
          'method': method,
          'params': params,
          'id': _requestId++,
        }),
      );
    } catch (_) {
      _handleDisconnect();
    }
  }

  Future<void> _closeChannel() async {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempt = 0;

    await _channelSubscription?.cancel();
    _channelSubscription = null;
    try {
      await _channel?.sink.close();
    } catch (_) {}
    _channel = null;
    _setState(WsConnectionState.disconnected);
  }

  void _setState(WsConnectionState next) {
    if (_currentState == next) return;
    _currentState = next;
    if (!_stateController.isClosed) {
      _stateController.add(next);
    }
  }

  Future<void> dispose() async {
    _isDisposed = true;
    _streamRefCounts.clear();
    await _closeChannel();
    await _messageController.close();
    await _stateController.close();
  }
}
