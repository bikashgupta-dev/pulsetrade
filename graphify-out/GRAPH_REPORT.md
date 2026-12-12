# Graph Report - pulsetrade  (2026-12-12)

## Corpus Check
- 95 files · ~22,289 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 54 file(s) not represented in the graph (top: .xcconfig 8, (none) 7, .xml 7)
- WARNING: 54 of 191 files seen (28%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 967 nodes · 1523 edges · 67 communities (58 shown, 9 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 16 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `36761628`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- binance_ws_client.dart
- Apple Runner Delegates
- Windows Runner Core
- Linux GTK Runner
- WatchlistBloc
- result.dart
- simulated_market_data_source.dart
- Pubspec Dependencies
- Terminal Color Tokens
- Market Pair Entities
- watchlist_bloc.dart
- OrderBook Data & Repo
- Terminal UI Widgets
- markets_page.dart
- app_router.dart
- binance_market_data_source.dart
- market_list_tile.dart
- OrderBook Entities
- Price Alert Model
- widget_test.dart
- binance_data_layer_test.dart
- Win32 Window Lifecycle
- Win32 DPI & Display
- package:flutter/material.dart
- order_book_panel.dart
- markets_bloc.dart
- watchlist_local_data_source.dart
- OrderBook State Model
- Watchlist Repository Impl
- markets_empty_state.dart
- Web App Manifest
- Windows View Controller
- Watchlist Repo Contract
- Windows Message Loop
- Win32 Handle Helpers
- Windows Plugin Registry
- price_chart_card.dart
- Numeric & Price Formatters
- market_filter_bar.dart
- quick_alert_sheet.dart
- Win32 Class Registrar
- Markets Repository Impl
- package:pulsetrade/features/markets/domain/entities/market_pair.dart
- Markets Repo Contract
- Dart Analyzer Config
- Win32 Point Helpers
- Win32 Size Helpers
- Android MainActivity
- service_locator.dart
- trade_page.dart
- watchlist_empty_state.dart
- pair_header_card.dart
- simulated_order_book_data_source.dart
- watchlist_state.dart
- pulsetrade
- LaunchImage.imageset/README.md
- Equatable
- markets_usecases.dart
- app_typography.dart
- package:pulsetrade/core/error/app_failure.dart
- binance_symbol_mapper.dart
- json_parsers.dart
- markets_data_source.dart

## God Nodes (most connected - your core abstractions)
1. `Win32Window` - 27 edges
2. `WatchlistBloc` - 25 edges
3. `MarketsBloc` - 19 edges
4. `OrderBookBloc` - 16 edges
5. `dependencies` - 13 edges
6. `FlutterWindow` - 12 edges
7. `MarketPair` - 9 edges
8. `WindowClassRegistrar` - 8 edges
9. `OrderBookSnapshot` - 8 edges
10. `AppFailure` - 8 edges

## Surprising Connections (you probably didn't know these)
- `main` --calls--> `OrderBookPairSelected`  [EXTRACTED]
  test/binance_data_layer_test.dart → lib/features/order_book/presentation/bloc/order_book_event.dart
- `wWinMain()` --calls--> `CreateAndAttachConsole()`  [INFERRED]
  windows/runner/main.cpp → windows/runner/utils.cpp
- `MockWatchPriceSeriesUseCase` --implements--> `WatchPriceSeriesUseCase`  [EXTRACTED]
  test/binance_data_layer_test.dart → lib/features/markets/domain/usecases/markets_usecases.dart
- `MockWatchOrderBookUseCase` --implements--> `WatchOrderBookUseCase`  [EXTRACTED]
  test/binance_data_layer_test.dart → lib/features/order_book/domain/usecases/watch_order_book_usecase.dart
- `WatchlistPage` --references--> `MarketsBloc`  [EXTRACTED]
  lib/features/watchlist/presentation/pages/watchlist_page.dart → lib/features/markets/presentation/bloc/markets_bloc.dart

## Import Cycles
- None detected.

## Communities (67 total, 9 thin omitted)

### Community 0 - "binance_ws_client.dart"
Cohesion: 0.05
Nodes (35): BinanceWsMessage, _channel, _channelFactory, _channelSubscription, _closeChannel, _connect, _connectInFlight, connectionState (+27 more)

### Community 1 - "Apple Runner Delegates"
Cohesion: 0.07
Nodes (11): Cocoa, Flutter, FlutterMacOS, AppDelegate, SceneDelegate, RunnerTests, AppDelegate, MainFlutterWindow (+3 more)

### Community 2 - "Windows Runner Core"
Cohesion: 0.11
Nodes (4): wWinMain(), CreateAndAttachConsole(), GetCommandLineArguments(), Utf8FromUtf16()

### Community 3 - "Linux GTK Runner"
Cohesion: 0.09
Nodes (14): fl_register_plugins(), main(), first_frame_cb(), my_application_activate(), my_application_class_init(), my_application_dispose(), my_application_init(), my_application_local_command_line() (+6 more)

### Community 4 - "WatchlistBloc"
Cohesion: 0.17
Nodes (19): build, build, WatchlistBloc, condition, id, pairSymbol, props, symbol (+11 more)

### Community 5 - "result.dart"
Cohesion: 0.14
Nodes (14): failure, failureOrNull, FailureResult, isFailure, isSuccess, props, Result, Success (+6 more)

### Community 6 - "simulated_market_data_source.dart"
Cohesion: 0.10
Nodes (17): _activeListeners, _controller, currentMarkets, dispose, _ensureTickerRunning, fetchMarkets, fetchPriceSeries, findPair (+9 more)

### Community 7 - "Pubspec Dependencies"
Cohesion: 0.07
Nodes (28): dependencies, bloc_concurrency, cupertino_icons, dio, equatable, fl_chart, flutter, flutter_bloc (+20 more)

### Community 8 - "Terminal Color Tokens"
Cohesion: 0.09
Nodes (20): accent, accentSoft, AppColors, background, bearish, bearishDepth, bearishSoft, border (+12 more)

### Community 9 - "Market Pair Entities"
Cohesion: 0.08
Nodes (22): baseAsset, change24hPercent, compactSymbol, copyWith, displayPair, high, high24h, index (+14 more)

### Community 10 - "watchlist_bloc.dart"
Cohesion: 0.11
Nodes (19): call, CreateAlertUseCase, DeleteAlertUseCase, GetAlertsUseCase, GetSavedPairsUseCase, _repository, ToggleAlertUseCase, ToggleSavedPairUseCase (+11 more)

### Community 11 - "OrderBook Data & Repo"
Cohesion: 0.14
Nodes (11): BinanceOrderBookDataSource, OrderBookDataSource, watchOrderBook, _dataSource, OrderBookRepositoryImpl, watchOrderBook, OrderBookSnapshot, OrderBookRepository (+3 more)

### Community 12 - "Terminal UI Widgets"
Cohesion: 0.14
Nodes (11): borderColor, borderRadius, build, changePercent, child, color, compact, onSelected (+3 more)

### Community 13 - "markets_page.dart"
Cohesion: 0.10
Nodes (7): AppShell, build, navigationShell, createState, dispose, _MarketColumnHeaders, _searchController

### Community 14 - "app_router.dart"
Cohesion: 0.15
Nodes (6): AppRouter, createRouter, marketsPath, router, tradePath, watchlistPath

### Community 15 - "binance_market_data_source.dart"
Cohesion: 0.07
Nodes (26): BinanceWsClient, _apiClient, _applyTickerUpdate, _decodeKlines, _decodeTickerList, fetchMarkets, fetchPriceSeries, _nextSparkline (+18 more)

### Community 16 - "market_list_tile.dart"
Cohesion: 0.14
Nodes (11): build, color, isWatchlisted, MarketListTile, onTap, onToggleWatchlist, paint, pair (+3 more)

### Community 17 - "OrderBook Entities"
Cohesion: 0.14
Nodes (12): asks, bids, depthRatio, markPrice, price, props, size, spread (+4 more)

### Community 18 - "Price Alert Model"
Cohesion: 0.14
Nodes (13): AlertCondition, condition, copyWith, createdAt, fromJson, fromName, id, isActive (+5 more)

### Community 19 - "widget_test.dart"
Cohesion: 0.15
Nodes (4): alertsBox, main, tempDir, watchlistBox

### Community 20 - "binance_data_layer_test.dart"
Cohesion: 0.05
Nodes (35): AppFailure, CacheFailure, cause, code, message, NetworkFailure, NotFoundFailure, props (+27 more)

### Community 21 - "Win32 Window Lifecycle"
Cohesion: 0.17
Nodes (6): Win32Window::Destroy(), Win32Window::GetClientArea(), Win32Window, child_content_, quit_on_close_, window_handle_

### Community 22 - "Win32 DPI & Display"
Cohesion: 0.21
Nodes (4): Win32Window::Show(), EnableNonClientDpiScaling, Scale(), Win32Window::Win32Window()

### Community 23 - "package:flutter/material.dart"
Cohesion: 0.25
Nodes (5): AppTheme, build, isConnected, MarketsHeader, statusLabel

### Community 24 - "order_book_panel.dart"
Cohesion: 0.09
Nodes (22): PriceChangeBadge, TerminalCard, TimeframePills, MarketFilterBar, alignBarRight, build, createState, _DepthRow (+14 more)

### Community 25 - "markets_bloc.dart"
Cohesion: 0.07
Nodes (36): MarketTimeframe, _applyFilters, MarketsBloc, _normalizeSymbol, _onFilterChanged, _onSearchChanged, _onStarted, _onTimeframeChanged (+28 more)

### Community 26 - "watchlist_local_data_source.dart"
Cohesion: 0.15
Nodes (12): _alertsBox, alertsBoxName, createAlert, _defaultPairs, deleteAlert, getAlerts, getSavedPairSymbols, _pairsKey (+4 more)

### Community 27 - "OrderBook State Model"
Cohesion: 0.18
Nodes (10): copyWith, errorMessage, OrderBookState, OrderBookStatus, priceSeries, props, selectedSymbol, snapshot (+2 more)

### Community 28 - "Watchlist Repository Impl"
Cohesion: 0.18
Nodes (8): WatchlistLocalDataSource, createAlert, deleteAlert, getAlerts, getSavedPairSymbols, _localDataSource, toggleAlert, toggleSavedPair

### Community 29 - "markets_empty_state.dart"
Cohesion: 0.14
Nodes (11): MarketFilter, build, filter, MarketsEmptyState, onReset, searchQuery, build, onRemove (+3 more)

### Community 30 - "Web App Manifest"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 31 - "Windows View Controller"
Cohesion: 0.20
Nodes (5): FlutterWindow::OnDestroy(), FlutterWindow, flutter_controller_, project_, Win32Window::OnDestroy()

### Community 32 - "Watchlist Repo Contract"
Cohesion: 0.20
Nodes (8): WatchlistRepositoryImpl, createAlert, deleteAlert, getAlerts, getSavedPairSymbols, toggleAlert, toggleSavedPair, WatchlistRepository

### Community 35 - "Windows Plugin Registry"
Cohesion: 0.25
Nodes (3): RegisterPlugins(), FlutterWindow::OnCreate(), Win32Window::OnCreate()

### Community 36 - "price_chart_card.dart"
Cohesion: 0.10
Nodes (17): MarketsPage, TradePage, OrderBookPanel, _OrderBookPanelState, build, _buildChart, createState, didUpdateWidget (+9 more)

### Community 37 - "Numeric & Price Formatters"
Cohesion: 0.22
Nodes (8): _adaptivePriceDecimals, compactNumber, currency, Formatters, _formatWithThousands, percentage, price, quantity

### Community 38 - "market_filter_bar.dart"
Cohesion: 0.17
Nodes (9): build, onClearSearch, onFilterSelected, onSearchChanged, onTimeframeSelected, searchController, searchQuery, selectedFilter (+1 more)

### Community 39 - "quick_alert_sheet.dart"
Cohesion: 0.15
Nodes (12): _applyPreset, build, _condition, createState, dispose, initState, label, onTap (+4 more)

### Community 40 - "Win32 Class Registrar"
Cohesion: 0.25
Nodes (3): WindowClassRegistrar, class_registered_, instance_

### Community 41 - "Markets Repository Impl"
Cohesion: 0.29
Nodes (5): _dataSource, getMarkets, getPriceSeries, watchMarkets, watchPriceSeries

### Community 42 - "package:pulsetrade/features/markets/domain/entities/market_pair.dart"
Cohesion: 0.18
Nodes (8): showPairSelectorSheet, PriceAlert, alert, build, livePair, onDelete, onToggle, PriceAlertTile

### Community 43 - "Markets Repo Contract"
Cohesion: 0.29
Nodes (6): MarketsRepositoryImpl, getMarkets, getPriceSeries, MarketsRepository, watchMarkets, watchPriceSeries

### Community 44 - "Dart Analyzer Config"
Cohesion: 0.50
Nodes (3): include, linter, rules

### Community 45 - "Win32 Point Helpers"
Cohesion: 0.50
Nodes (3): Point, x, y

### Community 46 - "Win32 Size Helpers"
Cohesion: 0.50
Nodes (3): Size, height, width

### Community 48 - "service_locator.dart"
Cohesion: 0.17
Nodes (3): init, ServiceLocator, sl

### Community 53 - "trade_page.dart"
Cohesion: 0.07
Nodes (28): _onDepthRequested, _onPairSelected, _onSeriesRequested, _onTimeframeSelected, OrderBookBloc, _watchOrderBook, _watchPriceSeries, OrderBookDepthRequested (+20 more)

### Community 54 - "watchlist_empty_state.dart"
Cohesion: 0.22
Nodes (7): actionLabel, build, icon, message, onAction, title, WatchlistEmptyState

### Community 55 - "pair_header_card.dart"
Cohesion: 0.22
Nodes (8): build, isWatchlisted, onSetAlert, onSwitchPair, onToggleWatchlist, pair, PairHeaderCard, symbol

### Community 56 - "simulated_order_book_data_source.dart"
Cohesion: 0.20
Nodes (6): _buildCumulativeLevels, _buildSnapshot, _marketDataSource, _random, _tickSize, watchOrderBook

### Community 57 - "watchlist_state.dart"
Cohesion: 0.18
Nodes (8): alerts, copyWith, errorMessage, isSaved, props, savedPairSymbols, status, WatchlistStatus

### Community 60 - "Equatable"
Cohesion: 0.40
Nodes (4): MarketPair, PricePoint, OrderBookLevel, WatchlistState

### Community 61 - "markets_usecases.dart"
Cohesion: 0.29
Nodes (5): call, GetMarketsUseCase, GetPriceSeriesUseCase, _repository, WatchMarketsUseCase

### Community 62 - "app_typography.dart"
Cohesion: 0.25
Nodes (6): AppTypography, monoCaption, monoPriceLarge, monoPriceMedium, monoPriceSmall, tabularFigures

### Community 63 - "package:pulsetrade/core/error/app_failure.dart"
Cohesion: 0.29
Nodes (4): BinanceApiClient, defaultBaseUrl, _dio, _mapDioException

### Community 64 - "binance_symbol_mapper.dart"
Cohesion: 0.29
Nodes (5): BinanceSymbolMapper, defaultExchangeSymbols, splitSymbol, toCanonicalSymbol, toExchangeSymbol

### Community 65 - "json_parsers.dart"
Cohesion: 0.40
Nodes (4): JsonParsers, parseDouble, parseInt, tryParseDouble

### Community 66 - "markets_data_source.dart"
Cohesion: 0.40
Nodes (4): fetchMarkets, fetchPriceSeries, watchMarkets, watchPriceSeries

## Knowledge Gaps
- **453 isolated node(s):** `statusLabel`, `isConnected`, `build`, `OrderBookLayout`, `label` (+448 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 606 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **9 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Win32Window` connect `Win32 Window Lifecycle` to `Windows Runner Core`, `Windows Plugin Registry`, `Win32 Handle Helpers`, `Win32 Point Helpers`, `Win32 Size Helpers`, `Win32 DPI & Display`, `Windows View Controller`?**
  _High betweenness centrality (0.061) - this node is a cross-community bridge._
- **What connects `statusLabel`, `isConnected`, `build` to the rest of the system?**
  _453 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `binance_ws_client.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.046511627906976744 - nodes in this community are weakly interconnected._
- **Why does `WatchlistBloc` connect `WatchlistBloc` to `quick_alert_sheet.dart`, `watchlist_bloc.dart`, `markets_page.dart`, `service_locator.dart`, `trade_page.dart`, `markets_bloc.dart`, `Equatable`?**
  _High betweenness centrality (0.026) - this node is a cross-community bridge._
- **Should `Apple Runner Delegates` be split into smaller, more focused modules?**
  _Cohesion score 0.07058823529411765 - nodes in this community are weakly interconnected._
- **Why does `OrderBookSnapshot` connect `OrderBook Data & Repo` to `binance_market_data_source.dart`, `OrderBook Entities`, `binance_data_layer_test.dart`, `simulated_order_book_data_source.dart`, `order_book_panel.dart`, `OrderBook State Model`, `Equatable`?**
  _High betweenness centrality (0.023) - this node is a cross-community bridge._
- **Should `Windows Runner Core` be split into smaller, more focused modules?**
  _Cohesion score 0.11333333333333333 - nodes in this community are weakly interconnected._