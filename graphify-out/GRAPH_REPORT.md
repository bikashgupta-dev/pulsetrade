# Graph Report - pulsetrade  (2026-12-12)

## Corpus Check
- Corpus is ~15,816 words - fits in a single context window. You may not need a graph.

## Summary
- 706 nodes · 1088 edges · 53 communities (45 shown, 8 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 16 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- OrderBook BLoC & Routing
- Apple Runner Delegates
- Windows Runner Core
- Linux GTK Runner
- Watchlist BLoC & State
- Core Failure & Result
- Simulated Market Feed
- Pubspec Dependencies
- Terminal Color Tokens
- Market Pair Entities
- Service Locator & UseCases
- OrderBook Data & Repo
- Terminal UI Widgets
- Quick Alert Sheet
- Hive Watchlist Storage
- Markets Page & Sparkline
- Widget & Unit Tests
- OrderBook Entities
- Price Alert Model
- GoRouter Configuration
- BLoC Event Contracts
- Win32 Window Lifecycle
- Win32 DPI & Display
- App Shell & Theme
- Trade & Market Rows
- Markets BLoC Logic
- Markets State Model
- OrderBook State Model
- Watchlist Repository Impl
- Watchlist Page & Cards
- Web App Manifest
- Windows View Controller
- Watchlist Repo Contract
- Windows Message Loop
- Win32 Handle Helpers
- Windows Plugin Registry
- Tabular Mono Typography
- Numeric & Price Formatters
- Markets BLoC Bindings
- Markets UseCases
- Win32 Class Registrar
- Markets Repository Impl
- Equatable Domain Models
- Markets Repo Contract
- Dart Analyzer Config
- Win32 Point Helpers
- Win32 Size Helpers
- Android MainActivity
- Stateful Page Widgets

## God Nodes (most connected - your core abstractions)
1. `Win32Window` - 27 edges
2. `WatchlistBloc` - 23 edges
3. `MarketsBloc` - 16 edges
4. `OrderBookBloc` - 16 edges
5. `FlutterWindow` - 12 edges
6. `dependencies` - 11 edges
7. `AppFailure` - 8 edges
8. `MarketTimeframe` - 8 edges
9. `WatchlistEvent` - 8 edges
10. `WindowClassRegistrar` - 8 edges

## Surprising Connections (you probably didn't know these)
- `build` --references--> `WatchlistBloc`  [EXTRACTED]
  lib/features/watchlist/presentation/pages/watchlist_page.dart → lib/features/watchlist/presentation/bloc/watchlist_bloc.dart
- `wWinMain()` --calls--> `CreateAndAttachConsole()`  [INFERRED]
  windows/runner/main.cpp → windows/runner/utils.cpp
- `MarketsRepositoryImpl` --implements--> `MarketsRepository`  [EXTRACTED]
  lib/features/markets/data/repositories/markets_repository_impl.dart → lib/features/markets/domain/repositories/markets_repository.dart
- `_TradePageState` --references--> `MarketsBloc`  [EXTRACTED]
  lib/features/order_book/presentation/pages/trade_page.dart → lib/features/markets/presentation/bloc/markets_bloc.dart
- `WatchlistPage` --references--> `MarketsBloc`  [EXTRACTED]
  lib/features/watchlist/presentation/pages/watchlist_page.dart → lib/features/markets/presentation/bloc/markets_bloc.dart

## Import Cycles
- None detected.

## Communities (53 total, 8 thin omitted)

### Community 0 - "OrderBook BLoC & Routing"
Cohesion: 0.06
Nodes (35): _getPriceSeries, _onPairSelected, _onTimeframeSelected, OrderBookBloc, _syncSeriesTip, _watchOrderBook, OrderBookEvent, OrderBookPairSelected (+27 more)

### Community 1 - "Apple Runner Delegates"
Cohesion: 0.07
Nodes (11): Cocoa, Flutter, FlutterMacOS, AppDelegate, SceneDelegate, RunnerTests, AppDelegate, MainFlutterWindow (+3 more)

### Community 2 - "Windows Runner Core"
Cohesion: 0.07
Nodes (13): alerts, copyWith, errorMessage, isSaved, props, savedPairSymbols, status, WatchlistState (+5 more)

### Community 3 - "Linux GTK Runner"
Cohesion: 0.09
Nodes (14): fl_register_plugins(), main(), first_frame_cb(), my_application_activate(), my_application_class_init(), my_application_dispose(), my_application_init(), my_application_local_command_line() (+6 more)

### Community 4 - "Watchlist BLoC & State"
Cohesion: 0.11
Nodes (26): _createAlert, _deleteAlert, _getAlerts, _getSavedPairs, _onAlertCreated, _onAlertDeleted, _onAlertToggled, _onPairToggled (+18 more)

### Community 5 - "Core Failure & Result"
Cohesion: 0.10
Nodes (22): AppFailure, CacheFailure, cause, code, message, NetworkFailure, NotFoundFailure, props (+14 more)

### Community 6 - "Simulated Market Feed"
Cohesion: 0.08
Nodes (19): _activeListeners, _controller, currentMarkets, dispose, _ensureTickerRunning, findPair, getPriceSeries, _markets (+11 more)

### Community 7 - "Pubspec Dependencies"
Cohesion: 0.08
Nodes (24): dependencies, bloc_concurrency, cupertino_icons, equatable, fl_chart, flutter, flutter_bloc, get_it (+16 more)

### Community 8 - "Terminal Color Tokens"
Cohesion: 0.09
Nodes (20): accent, accentSoft, AppColors, background, bearish, bearishDepth, bearishSoft, border (+12 more)

### Community 9 - "Market Pair Entities"
Cohesion: 0.11
Nodes (17): baseAsset, change24hPercent, copyWith, displayPair, high24h, index, isBullish, label (+9 more)

### Community 10 - "Service Locator & UseCases"
Cohesion: 0.14
Nodes (11): init, ServiceLocator, sl, call, CreateAlertUseCase, DeleteAlertUseCase, GetAlertsUseCase, GetSavedPairsUseCase (+3 more)

### Community 11 - "OrderBook Data & Repo"
Cohesion: 0.16
Nodes (8): SimulatedOrderBookDataSource, _dataSource, watchOrderBook, OrderBookRepository, watchOrderBook, call, _repository, WatchOrderBookUseCase

### Community 12 - "Terminal UI Widgets"
Cohesion: 0.13
Nodes (11): borderColor, borderRadius, build, changePercent, child, color, compact, onSelected (+3 more)

### Community 13 - "Quick Alert Sheet"
Cohesion: 0.13
Nodes (12): _applyPreset, build, _condition, createState, dispose, initState, label, onTap (+4 more)

### Community 14 - "Hive Watchlist Storage"
Cohesion: 0.14
Nodes (12): _alertsBox, alertsBoxName, createAlert, _defaultPairs, deleteAlert, getAlerts, getSavedPairSymbols, _pairsKey (+4 more)

### Community 15 - "Markets Page & Sparkline"
Cohesion: 0.14
Nodes (11): color, createState, dispose, onTap, paint, pair, points, _searchController (+3 more)

### Community 16 - "Widget & Unit Tests"
Cohesion: 0.14
Nodes (4): alertsBox, main, tempDir, watchlistBox

### Community 17 - "OrderBook Entities"
Cohesion: 0.14
Nodes (12): asks, bids, depthRatio, markPrice, price, props, size, spread (+4 more)

### Community 18 - "Price Alert Model"
Cohesion: 0.14
Nodes (13): AlertCondition, condition, copyWith, createdAt, fromJson, fromName, id, isActive (+5 more)

### Community 19 - "GoRouter Configuration"
Cohesion: 0.15
Nodes (6): AppRouter, createRouter, marketsPath, router, tradePath, watchlistPath

### Community 20 - "BLoC Event Contracts"
Cohesion: 0.18
Nodes (9): MarketFilter, MarketTimeframe, filter, props, query, timeframe, props, symbol (+1 more)

### Community 21 - "Win32 Window Lifecycle"
Cohesion: 0.17
Nodes (6): Win32Window::Destroy(), Win32Window::GetClientArea(), Win32Window, child_content_, quit_on_close_, window_handle_

### Community 22 - "Win32 DPI & Display"
Cohesion: 0.21
Nodes (4): Win32Window::Show(), EnableNonClientDpiScaling, Scale(), Win32Window::Win32Window()

### Community 23 - "App Shell & Theme"
Cohesion: 0.20
Nodes (4): AppShell, build, navigationShell, AppTheme

### Community 24 - "Trade & Market Rows"
Cohesion: 0.18
Nodes (10): PriceChangeBadge, TerminalCard, TimeframePills, _MarketColumnHeaders, _MarketRow, _MarketsHeader, _DepthRow, _OrderBookCard (+2 more)

### Community 25 - "Markets BLoC Logic"
Cohesion: 0.18
Nodes (6): _applyFilters, _onFilterChanged, _onSearchChanged, _onStarted, _onTimeframeChanged, _watchMarkets

### Community 26 - "Markets State Model"
Cohesion: 0.18
Nodes (10): allMarkets, copyWith, errorMessage, filter, filteredMarkets, MarketsStatus, props, searchQuery (+2 more)

### Community 27 - "OrderBook State Model"
Cohesion: 0.18
Nodes (10): OrderBookSnapshot, copyWith, errorMessage, OrderBookStatus, priceSeries, props, selectedSymbol, snapshot (+2 more)

### Community 28 - "Watchlist Repository Impl"
Cohesion: 0.18
Nodes (8): WatchlistLocalDataSource, createAlert, deleteAlert, getAlerts, getSavedPairSymbols, _localDataSource, toggleAlert, toggleSavedPair

### Community 29 - "Watchlist Page & Cards"
Cohesion: 0.18
Nodes (7): alert, _AlertCard, build, livePair, pair, _SavedPairCard, WatchlistPage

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

### Community 36 - "Tabular Mono Typography"
Cohesion: 0.22
Nodes (6): AppTypography, monoCaption, monoPriceLarge, monoPriceMedium, monoPriceSmall, tabularFigures

### Community 37 - "Numeric & Price Formatters"
Cohesion: 0.22
Nodes (8): _adaptivePriceDecimals, compactNumber, currency, Formatters, _formatWithThousands, percentage, price, quantity

### Community 38 - "Markets BLoC Bindings"
Cohesion: 0.39
Nodes (9): MarketsBloc, MarketsEvent, MarketsFilterChanged, MarketsSearchChanged, MarketsStarted, MarketsTimeframeChanged, MarketsState, build (+1 more)

### Community 39 - "Markets UseCases"
Cohesion: 0.25
Nodes (6): MarketsRepository, call, GetMarketsUseCase, GetPriceSeriesUseCase, _repository, WatchMarketsUseCase

### Community 40 - "Win32 Class Registrar"
Cohesion: 0.25
Nodes (3): WindowClassRegistrar, class_registered_, instance_

### Community 41 - "Markets Repository Impl"
Cohesion: 0.29
Nodes (5): SimulatedMarketDataSource, _dataSource, getMarkets, getPriceSeries, watchMarkets

### Community 42 - "Equatable Domain Models"
Cohesion: 0.33
Nodes (5): MarketPair, PricePoint, OrderBookLevel, OrderBookState, PriceAlert

### Community 43 - "Markets Repo Contract"
Cohesion: 0.40
Nodes (3): getMarkets, getPriceSeries, watchMarkets

### Community 44 - "Dart Analyzer Config"
Cohesion: 0.50
Nodes (3): include, linter, rules

### Community 45 - "Win32 Point Helpers"
Cohesion: 0.50
Nodes (3): Point, x, y

### Community 46 - "Win32 Size Helpers"
Cohesion: 0.50
Nodes (3): Size, height, width

## Knowledge Gaps
- **292 isolated node(s):** `ServiceLocator`, `sl`, `init`, `message`, `code` (+287 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 413 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **8 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Win32Window` connect `Win32 Window Lifecycle` to `Windows Runner Core`, `Windows Plugin Registry`, `Win32 Handle Helpers`, `Win32 Point Helpers`, `Win32 Size Helpers`, `Win32 DPI & Display`, `Windows View Controller`?**
  _High betweenness centrality (0.079) - this node is a cross-community bridge._
- **What connects `ServiceLocator`, `sl`, `init` to the rest of the system?**
  _292 weakly-connected nodes found - possible missing edges._
- **Should `OrderBook BLoC & Routing` be split into smaller, more focused modules?**
  _Cohesion score 0.05877551020408163 - nodes in this community are weakly interconnected._
- **Why does `WatchlistBloc` connect `Watchlist BLoC & State` to `OrderBook BLoC & Routing`, `Windows Runner Core`, `Service Locator & UseCases`, `Quick Alert Sheet`, `Watchlist Page & Cards`?**
  _High betweenness centrality (0.034) - this node is a cross-community bridge._
- **Should `Apple Runner Delegates` be split into smaller, more focused modules?**
  _Cohesion score 0.07058823529411765 - nodes in this community are weakly interconnected._
- **Why does `FlutterWindow` connect `Windows View Controller` to `Windows Message Loop`, `Windows Runner Core`, `Windows Plugin Registry`, `Win32 Window Lifecycle`?**
  _High betweenness centrality (0.025) - this node is a cross-community bridge._
- **Should `Windows Runner Core` be split into smaller, more focused modules?**
  _Cohesion score 0.07394957983193277 - nodes in this community are weakly interconnected._