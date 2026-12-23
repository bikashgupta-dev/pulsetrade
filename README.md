# PulseTrade - Real-Time Crypto Trading Terminal

A production-ready cross-platform Flutter application implementing a real-time cryptocurrency market terminal powered by Clean Architecture, BLoC state management, live Binance Spot REST & WebSocket feeds, interactive charts, and local Hive persistence.

## 📸 Screenshots

| Markets | Trade & Order Book | Quick Price Alert | Watchlist |
| :---: | :---: | :---: | :---: |
| ![PulseTrade Markets](assets/screenshots/pulse-trade-markets.jpg) | ![PulseTrade Trade & Order Book](assets/screenshots/pulse-trade-order-book.jpg) | ![PulseTrade Quick Price Alert](assets/screenshots/pulse-trade-price-alert.jpg) | ![PulseTrade Watchlist](assets/screenshots/pulse-trade-watchlist.jpg) |

## 🚀 Features

### State Management
- **BLoC (`flutter_bloc`)** - Predictable, decoupled, and testable event-driven state management
- **Concurrency Control (`bloc_concurrency`)** - `restartable()` event transformers to cancel stale streams on pair, search, or timeframe switches
- **Equatable** - Value equality for states, events, entities, and `Result` / `AppFailure` types

### Networking & API
- **Binance Spot REST API v3 (`dio`)** - Live market tickers (`/ticker/24hr`), candlestick klines (`/klines`), and order book snapshots (`/depth`)
- **CoinGecko Fallback** - Automatic fallback to CoinGecko `/coins/markets` when the Binance `/ticker/24hr` request fails
- **Functional Error Handling** - Typed `Result<T>` (`Success` / `FailureResult`) paired with sealed `AppFailure` variants (`NetworkFailure`, `CacheFailure`, `ValidationFailure`, `NotFoundFailure`, `UnexpectedFailure`)
- **Symbol Mapping & Parsing** - Canonical symbol translation (`BTC-USDT` ↔ `BTCUSDT`) and defensive numeric JSON parsing

### Local Persistence
- **Hive (`hive_flutter`)** - Lightweight local key-value storage for saved watchlist pairs (`watchlist_box`) and price alerts (`alerts_box`)
- **Alert Engine** - Create, toggle, delete, and auto-trigger `above` / `below` price alerts as live market ticks arrive
- **Default Seed Data** - Pre-seeded watchlist pairs (`BTC-USDT`, `ETH-USDT`, `SOL-USDT`) and a starter BTC alert on first launch

### Real-time Communication
- **WebSocket Channel (`web_socket_channel`)** - Platform-agnostic (`kIsWeb`-safe) client for Binance combined Spot streams (`wss://stream.binance.com:9443/stream`)
- **Connection Management** - Automatic reconnection with exponential backoff (1s initial, capped at 30s)
- **Reference-Counted Subscriptions** - Shared `SUBSCRIBE` / `UNSUBSCRIBE` control frames across concurrent listeners
- **Live Order Book Sync** - REST `/depth` snapshot + buffered `@depth@100ms` diff stream with automatic sequence-gap resync
- **Connection Status Tracking** - Broadcast `WsConnectionState` (`disconnected`, `connecting`, `connected`, `reconnecting`) surfaced in the UI

### Navigation & Architecture
- **Clean Architecture** - Feature-first separation into `data`, `domain`, and `presentation` layers (`markets`, `order_book`, `watchlist`)
- **GoRouter (`StatefulShellRoute.indexedStack`)** - Persistent bottom navigation shell across `/markets`, `/trade?pair=<symbol>`, and `/watchlist`
- **Dependency Injection (`get_it`)** - Centralized `ServiceLocator` with a toggleable `useMockData` flag for offline development and widget testing

### Charts & Theming
- **Interactive Charts (`fl_chart`)** - Live price series across `1m`, `15m`, `1h`, and `1d` timeframes plus sparklines on market tiles
- **Material 3 Dark Terminal Theme** - Purpose-built dark palette (`AppColors`) with bullish/bearish semantic depth tokens
- **Typography (`google_fonts`)** - `Inter` UI typography paired with `JetBrains Mono` tabular figures so live prices never jitter horizontally

## 📁 Project Structure

```
lib/
├── core/
│   ├── di/
│   │   └── service_locator.dart                 # GetIt DI container & mock/live toggle
│   ├── error/
│   │   └── app_failure.dart                     # Sealed AppFailure hierarchy
│   ├── network/
│   │   ├── binance_api_client.dart              # Dio REST client for Binance Spot v3
│   │   └── binance_ws_client.dart               # WebSocket client with backoff & ref-counting
│   ├── result/
│   │   └── result.dart                          # Sealed Result<T> (Success / FailureResult)
│   ├── router/
│   │   ├── app_router.dart                      # GoRouter StatefulShellRoute definitions
│   │   └── app_shell.dart                       # Persistent bottom navigation shell
│   ├── theme/
│   │   ├── app_colors.dart                      # Dark trading terminal color tokens
│   │   ├── app_theme.dart                       # Material 3 dark ThemeData
│   │   └── app_typography.dart                  # Inter + JetBrains Mono tabular figures
│   ├── utils/
│   │   ├── formatters.dart                      # Adaptive price, currency, % & compact formatters
│   │   └── json_parsers.dart                    # Safe numeric parsing helpers
│   └── widgets/
│       └── terminal_widgets.dart                # Shared terminal UI components
├── features/
│   ├── markets/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── binance_market_data_source.dart
│   │   │   │   ├── markets_data_source.dart
│   │   │   │   └── simulated_market_data_source.dart
│   │   │   ├── models/
│   │   │   │   └── binance_symbol_mapper.dart
│   │   │   └── repositories/
│   │   │       └── markets_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── market_pair.dart
│   │   │   ├── repositories/
│   │   │   │   └── markets_repository.dart
│   │   │   └── usecases/
│   │   │       └── markets_usecases.dart
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   ├── markets_bloc.dart
│   │       │   ├── markets_event.dart
│   │       │   └── markets_state.dart
│   │       ├── pages/
│   │       │   └── markets_page.dart
│   │       └── widgets/
│   │           ├── market_filter_bar.dart
│   │           ├── market_list_tile.dart
│   │           ├── markets_empty_state.dart
│   │           └── markets_header.dart
│   ├── order_book/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── binance_order_book_data_source.dart
│   │   │   │   ├── order_book_data_source.dart
│   │   │   │   └── simulated_order_book_data_source.dart
│   │   │   └── repositories/
│   │   │       └── order_book_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── order_book_entities.dart
│   │   │   ├── repositories/
│   │   │   │   └── order_book_repository.dart
│   │   │   └── usecases/
│   │   │       └── watch_order_book_usecase.dart
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   ├── order_book_bloc.dart
│   │       │   ├── order_book_event.dart
│   │       │   └── order_book_state.dart
│   │       ├── pages/
│   │       │   └── trade_page.dart
│   │       └── widgets/
│   │           ├── order_book_panel.dart
│   │           ├── pair_header_card.dart
│   │           ├── pair_selector_sheet.dart
│   │           └── price_chart_card.dart
│   └── watchlist/
│       ├── data/
│       │   ├── datasources/
│       │   │   └── watchlist_local_data_source.dart
│       │   └── repositories/
│       │       └── watchlist_repository_impl.dart
│       ├── domain/
│       │   ├── entities/
│       │   │   └── price_alert.dart
│       │   ├── repositories/
│       │   │   └── watchlist_repository.dart
│       │   └── usecases/
│       │       └── watchlist_usecases.dart
│       └── presentation/
│           ├── bloc/
│           │   ├── watchlist_bloc.dart
│           │   ├── watchlist_event.dart
│           │   └── watchlist_state.dart
│           ├── pages/
│           │   └── watchlist_page.dart
│           └── widgets/
│               ├── price_alert_tile.dart
│               ├── quick_alert_sheet.dart
│               ├── watchlist_empty_state.dart
│               └── watchlist_pair_tile.dart
└── main.dart                                    # App entry point

test/
├── binance_data_layer_test.dart                 # REST, WebSocket & order book sync tests
├── markets_order_book_bloc_test.dart            # MarketsBloc & OrderBookBloc unit tests
└── widget_test.dart                             # End-to-end widget, routing & formatter tests
```

## 🛠 Setup & Installation

### Prerequisites
- Dart SDK (`^3.11.5`)
- Flutter SDK (compatible with Dart `^3.11.5`)

### Installation
1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run static analysis:
   ```bash
   flutter analyze
   ```

4. Run the app:
   ```bash
   flutter run
   ```

## 🔧 Configuration

### API & WebSocket Endpoints
- **Binance Spot REST base URL**: `BinanceApiClient.defaultBaseUrl` (`https://api.binance.com/api/v3`) in `lib/core/network/binance_api_client.dart`
- **CoinGecko fallback URL**: `https://api.coingecko.com/api/v3/coins/markets` in `lib/features/markets/data/datasources/binance_market_data_source.dart`
- **Binance Spot WebSocket endpoint**: `BinanceWsClient.defaultEndpoint` (`wss://stream.binance.com:9443/stream`) in `lib/core/network/binance_ws_client.dart`

### Default Market Pairs
Configure the ordered list of tracked pairs in:
- `lib/features/markets/data/models/binance_symbol_mapper.dart` (`defaultExchangeSymbols`: `BTCUSDT`, `ETHUSDT`, `SOLUSDT`, `BNBUSDT`, `XRPUSDT`, `ADAUSDT`)

### Live vs. Simulated Data Mode
Toggle mock data sources when initializing `ServiceLocator` in `lib/core/di/service_locator.dart`:

```dart
await ServiceLocator.init(useMockData: true); // Uses SimulatedMarketDataSource & SimulatedOrderBookDataSource
```

## 📱 Usage Examples

### State Management with BLoC
```dart
// Dispatch events
context.read<MarketsBloc>().add(const MarketsStarted());
context.read<MarketsBloc>().add(const MarketsSearchChanged('BTC'));
context.read<OrderBookBloc>().add(const OrderBookPairSelected('ETH-USDT'));

// Select a new chart timeframe
context.read<OrderBookBloc>().add(
  const OrderBookTimeframeSelected(MarketTimeframe.h1),
);
```

### API Calls with `BinanceApiClient` & `Result<T>`
```dart
final apiClient = ServiceLocator.sl<BinanceApiClient>();

final result = await apiClient.get<Map<String, dynamic>>(
  '/depth',
  queryParameters: {'symbol': 'BTCUSDT', 'limit': 20},
  decoder: (data) => data as Map<String, dynamic>,
);

result.fold(
  onFailure: (failure) => debugPrint('Error: ${failure.message}'),
  onSuccess: (snapshot) => debugPrint('Loaded snapshot: $snapshot'),
);
```

### WebSocket Communication with `BinanceWsClient`
```dart
final wsClient = ServiceLocator.sl<BinanceWsClient>();

// Subscribe to a single combined stream
final klineStream = wsClient.streamFor('btcusdt@kline_1h');

// Subscribe to one or more streams with reference counting
final subscription = wsClient.subscribe(const ['!miniTicker@arr']).listen(
  (message) {
    // Handle message.stream and message.data
  },
);

// Observe connection lifecycle
wsClient.connectionState.listen((state) {
  // disconnected | connecting | connected | reconnecting
});
```

### Local Persistence with Hive
```dart
final localDataSource = ServiceLocator.sl<WatchlistLocalDataSource>();

// Manage saved pairs
final pairs = await localDataSource.getSavedPairSymbols();
await localDataSource.toggleSavedPair('ETH-USDT');

// Create and manage price alerts
await localDataSource.createAlert(
  PriceAlert(
    id: 'btc-100k',
    pairSymbol: 'BTC-USDT',
    targetPrice: 100000.0,
    condition: AlertCondition.above,
    isActive: true,
    createdAt: DateTime.now(),
  ),
);
```

## 🎨 Theming

PulseTrade uses a custom Material 3 dark terminal theme built around `AppColors` and `AppTypography`:

```dart
MaterialApp.router(
  title: 'PulseTrade',
  debugShowCheckedModeBanner: false,
  theme: AppTheme.dark,
  routerConfig: router ?? AppRouter.router,
);
```

- **Surface Palette**: `#0A0E14` background, `#111622` surface, `#161D2B` elevated cards
- **Semantic Trading Colors**: `#00C853` bullish, `#FF3B5C` bearish, `#38BDF8` accent, `#F59E0B` warning
- **Tabular Figures**: `AppTypography.monoPriceLarge()`, `monoPriceMedium()`, `monoPriceSmall()`, and `monoCaption()` use `JetBrains Mono` with `FontFeature.tabularFigures()`

## 🧪 Testing

Run the full test suite:

```bash
flutter test
```

The project includes unit, BLoC, data-layer, and widget tests powered by `mocktail` and `bloc_test`:
- `test/binance_data_layer_test.dart` - REST client error mapping, WebSocket reconnection/reference counting, and order book snapshot/diff syncing
- `test/markets_order_book_bloc_test.dart` - State transitions and filtering logic for `MarketsBloc` and `OrderBookBloc`
- `test/widget_test.dart` - App rendering, routing, Hive-backed watchlist/alert flows (using `useMockData: true`), and `Formatters` tests

## 📦 Dependencies

### Core Dependencies
- `flutter_bloc` - BLoC state management
- `bloc_concurrency` - Stream event transformers (`restartable`)
- `equatable` - Value equality for states, events, and entities
- `get_it` - Dependency injection service locator
- `go_router` - Declarative routing with stateful bottom-nav shell
- `fl_chart` - Interactive market charts and sparklines
- `hive_flutter` - Local key-value persistence
- `google_fonts` - `Inter` and `JetBrains Mono` typography
- `dio` - HTTP client for Binance Spot REST API v3 & CoinGecko fallback
- `web_socket_channel` - Cross-platform WebSocket streaming

### Development Dependencies
- `flutter_test` - Flutter unit and widget testing framework
- `flutter_lints` - Recommended Dart/Flutter lint rules
- `mocktail` - Mocking library for unit and BLoC tests
- `bloc_test` - BLoC state transition testing utilities

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Run `flutter analyze` and `flutter test`
6. Submit a pull request

## 📄 License

This project is licensed under the MIT License.

## 🆘 Support

For support and questions:
- Create an issue in the repository
- Check the documentation
- Review the test suite and example data sources

---

**Built with ❤️ using Flutter and modern development practices**
