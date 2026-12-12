# Graph Report - pulsetrade  (2026-12-12)

## Corpus Check
- 86 files · ~17,714 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 54 file(s) not represented in the graph (top: .xcconfig 8, (none) 7, .xml 7)
- WARNING: 54 of 182 files seen (30%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 801 nodes · 1262 edges · 62 communities (53 shown, 9 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 16 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `c11066db`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- order_book_bloc.dart
- Apple Runner Delegates
- Windows Runner Core
- Linux GTK Runner
- quick_alert_sheet.dart
- Result
- simulated_market_data_source.dart
- Pubspec Dependencies
- Terminal Color Tokens
- Market Pair Entities
- service_locator.dart
- OrderBook Data & Repo
- Terminal UI Widgets
- trade_page.dart
- watchlist_local_data_source.dart
- markets_page.dart
- market_list_tile.dart
- OrderBook Entities
- Price Alert Model
- widget_test.dart
- app_failure.dart
- Win32 Window Lifecycle
- Win32 DPI & Display
- package:flutter/material.dart
- order_book_panel.dart
- MarketsBloc
- Markets State Model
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
- markets_bloc.dart
- Win32 Class Registrar
- Markets Repository Impl
- package:pulsetrade/features/markets/domain/entities/market_pair.dart
- Markets Repo Contract
- Dart Analyzer Config
- Win32 Point Helpers
- Win32 Size Helpers
- Android MainActivity
- State
- main.dart
- watchlist_empty_state.dart
- pair_header_card.dart
- OrderBookBloc
- watchlist_state.dart
- pulsetrade
- LaunchImage.imageset/README.md
- Equatable
- markets_usecases.dart

## God Nodes (most connected - your core abstractions)
1. `Win32Window` - 27 edges
2. `WatchlistBloc` - 25 edges
3. `MarketsBloc` - 19 edges
4. `OrderBookBloc` - 14 edges
5. `FlutterWindow` - 12 edges
6. `dependencies` - 11 edges
7. `MarketPair` - 9 edges
8. `WindowClassRegistrar` - 8 edges
9. `_TradePageState` - 8 edges
10. `AppFailure` - 8 edges

## Surprising Connections (you probably didn't know these)
- `_resetFilters` --references--> `MarketsBloc`  [EXTRACTED]
  lib/features/markets/presentation/pages/markets_page.dart → lib/features/markets/presentation/bloc/markets_bloc.dart
- `wWinMain()` --calls--> `CreateAndAttachConsole()`  [INFERRED]
  windows/runner/main.cpp → windows/runner/utils.cpp
- `_MarketsPageState` --references--> `WatchlistBloc`  [EXTRACTED]
  lib/features/markets/presentation/pages/markets_page.dart → lib/features/watchlist/presentation/bloc/watchlist_bloc.dart
- `initState` --references--> `WatchlistBloc`  [EXTRACTED]
  lib/features/markets/presentation/pages/markets_page.dart → lib/features/watchlist/presentation/bloc/watchlist_bloc.dart
- `build` --references--> `MarketsBloc`  [EXTRACTED]
  lib/features/markets/presentation/pages/markets_page.dart → lib/features/markets/presentation/bloc/markets_bloc.dart

## Import Cycles
- None detected.

## Communities (62 total, 9 thin omitted)

### Community 0 - "order_book_bloc.dart"
Cohesion: 0.18
Nodes (5): _getPriceSeries, _onPairSelected, _onTimeframeSelected, _syncSeriesTip, _watchOrderBook

### Community 1 - "Apple Runner Delegates"
Cohesion: 0.07
Nodes (11): Cocoa, Flutter, FlutterMacOS, AppDelegate, SceneDelegate, RunnerTests, AppDelegate, MainFlutterWindow (+3 more)

### Community 2 - "Windows Runner Core"
Cohesion: 0.13
Nodes (4): wWinMain(), CreateAndAttachConsole(), GetCommandLineArguments(), Utf8FromUtf16()

### Community 3 - "Linux GTK Runner"
Cohesion: 0.09
Nodes (14): fl_register_plugins(), main(), first_frame_cb(), my_application_activate(), my_application_class_init(), my_application_dispose(), my_application_init(), my_application_local_command_line() (+6 more)

### Community 4 - "quick_alert_sheet.dart"
Cohesion: 0.06
Nodes (42): build, AlertCondition, _createAlert, _deleteAlert, _getAlerts, _getSavedPairs, _onAlertCreated, _onAlertDeleted (+34 more)

### Community 5 - "Result"
Cohesion: 0.47
Nodes (6): FailureResult, Result, Success, MarketsRepositoryImpl, MarketsRepository, OrderBookRepositoryImpl

### Community 6 - "simulated_market_data_source.dart"
Cohesion: 0.06
Nodes (25): AppTypography, monoCaption, monoPriceLarge, monoPriceMedium, monoPriceSmall, tabularFigures, _activeListeners, _controller (+17 more)

### Community 7 - "Pubspec Dependencies"
Cohesion: 0.08
Nodes (24): dependencies, bloc_concurrency, cupertino_icons, equatable, fl_chart, flutter, flutter_bloc, get_it (+16 more)

### Community 8 - "Terminal Color Tokens"
Cohesion: 0.09
Nodes (20): accent, accentSoft, AppColors, background, bearish, bearishDepth, bearishSoft, border (+12 more)

### Community 9 - "Market Pair Entities"
Cohesion: 0.06
Nodes (25): failure, failureOrNull, isFailure, isSuccess, props, value, valueOrNull, baseAsset (+17 more)

### Community 10 - "service_locator.dart"
Cohesion: 0.14
Nodes (11): init, ServiceLocator, sl, call, CreateAlertUseCase, DeleteAlertUseCase, GetAlertsUseCase, GetSavedPairsUseCase (+3 more)

### Community 11 - "OrderBook Data & Repo"
Cohesion: 0.15
Nodes (8): SimulatedOrderBookDataSource, _dataSource, watchOrderBook, OrderBookRepository, watchOrderBook, call, _repository, WatchOrderBookUseCase

### Community 12 - "Terminal UI Widgets"
Cohesion: 0.14
Nodes (11): borderColor, borderRadius, build, changePercent, child, color, compact, onSelected (+3 more)

### Community 13 - "trade_page.dart"
Cohesion: 0.14
Nodes (3): createState, pairSymbol, _resolveActivePair

### Community 14 - "watchlist_local_data_source.dart"
Cohesion: 0.07
Nodes (18): AppRouter, createRouter, marketsPath, router, tradePath, watchlistPath, _alertsBox, alertsBoxName (+10 more)

### Community 15 - "markets_page.dart"
Cohesion: 0.20
Nodes (5): build, createState, dispose, _resetFilters, _searchController

### Community 16 - "market_list_tile.dart"
Cohesion: 0.14
Nodes (11): build, color, isWatchlisted, MarketListTile, onTap, onToggleWatchlist, paint, pair (+3 more)

### Community 17 - "OrderBook Entities"
Cohesion: 0.15
Nodes (12): asks, bids, depthRatio, markPrice, price, props, size, spread (+4 more)

### Community 18 - "Price Alert Model"
Cohesion: 0.14
Nodes (12): condition, copyWith, createdAt, fromJson, fromName, id, isActive, label (+4 more)

### Community 19 - "widget_test.dart"
Cohesion: 0.17
Nodes (4): alertsBox, main, tempDir, watchlistBox

### Community 20 - "app_failure.dart"
Cohesion: 0.24
Nodes (10): AppFailure, CacheFailure, cause, code, message, NetworkFailure, NotFoundFailure, props (+2 more)

### Community 21 - "Win32 Window Lifecycle"
Cohesion: 0.17
Nodes (6): Win32Window::Destroy(), Win32Window::GetClientArea(), Win32Window, child_content_, quit_on_close_, window_handle_

### Community 22 - "Win32 DPI & Display"
Cohesion: 0.21
Nodes (4): Win32Window::Show(), EnableNonClientDpiScaling, Scale(), Win32Window::Win32Window()

### Community 23 - "package:flutter/material.dart"
Cohesion: 0.16
Nodes (8): AppShell, build, navigationShell, AppTheme, build, isConnected, MarketsHeader, statusLabel

### Community 24 - "order_book_panel.dart"
Cohesion: 0.09
Nodes (22): PriceChangeBadge, TerminalCard, TimeframePills, _MarketColumnHeaders, alignBarRight, build, createState, _DepthRow (+14 more)

### Community 25 - "MarketsBloc"
Cohesion: 0.25
Nodes (14): MarketsBloc, filter, MarketsEvent, MarketsFilterChanged, MarketsSearchChanged, MarketsStarted, MarketsTimeframeChanged, MarketsWatchlistSynced (+6 more)

### Community 26 - "Markets State Model"
Cohesion: 0.15
Nodes (11): allMarkets, copyWith, errorMessage, filter, filteredMarkets, MarketsStatus, props, searchQuery (+3 more)

### Community 27 - "OrderBook State Model"
Cohesion: 0.13
Nodes (13): MarketTimeframe, props, symbol, timeframe, copyWith, errorMessage, OrderBookStatus, priceSeries (+5 more)

### Community 28 - "Watchlist Repository Impl"
Cohesion: 0.18
Nodes (8): WatchlistLocalDataSource, createAlert, deleteAlert, getAlerts, getSavedPairSymbols, _localDataSource, toggleAlert, toggleSavedPair

### Community 29 - "markets_empty_state.dart"
Cohesion: 0.25
Nodes (6): MarketFilter, build, filter, MarketsEmptyState, onReset, searchQuery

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
Cohesion: 0.15
Nodes (10): build, _buildChart, createState, didUpdateWidget, _formatTimestamp, onTimeframeSelected, pair, series (+2 more)

### Community 37 - "Numeric & Price Formatters"
Cohesion: 0.22
Nodes (8): _adaptivePriceDecimals, compactNumber, currency, Formatters, _formatWithThousands, percentage, price, quantity

### Community 38 - "market_filter_bar.dart"
Cohesion: 0.17
Nodes (10): build, MarketFilterBar, onClearSearch, onFilterSelected, onSearchChanged, onTimeframeSelected, searchController, searchQuery (+2 more)

### Community 39 - "markets_bloc.dart"
Cohesion: 0.20
Nodes (8): _applyFilters, _normalizeSymbol, _onFilterChanged, _onSearchChanged, _onStarted, _onTimeframeChanged, _onWatchlistSynced, _watchMarkets

### Community 40 - "Win32 Class Registrar"
Cohesion: 0.25
Nodes (3): WindowClassRegistrar, class_registered_, instance_

### Community 41 - "Markets Repository Impl"
Cohesion: 0.29
Nodes (5): SimulatedMarketDataSource, _dataSource, getMarkets, getPriceSeries, watchMarkets

### Community 42 - "package:pulsetrade/features/markets/domain/entities/market_pair.dart"
Cohesion: 0.13
Nodes (13): MarketPair, showPairSelectorSheet, alert, build, livePair, onDelete, onToggle, PriceAlertTile (+5 more)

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

### Community 48 - "State"
Cohesion: 0.25
Nodes (7): MarketsPage, TradePage, OrderBookPanel, _OrderBookPanelState, PriceChartCard, _PriceChartCardState, QuickAlertSheet

### Community 53 - "main.dart"
Cohesion: 0.18
Nodes (6): build, init, initFlutter, main, PulseTradeApp, router

### Community 54 - "watchlist_empty_state.dart"
Cohesion: 0.22
Nodes (7): actionLabel, build, icon, message, onAction, title, WatchlistEmptyState

### Community 55 - "pair_header_card.dart"
Cohesion: 0.22
Nodes (8): build, isWatchlisted, onSetAlert, onSwitchPair, onToggleWatchlist, pair, PairHeaderCard, symbol

### Community 56 - "OrderBookBloc"
Cohesion: 0.43
Nodes (7): OrderBookBloc, OrderBookEvent, OrderBookPairSelected, OrderBookTimeframeSelected, didUpdateWidget, initState, _TradePageState

### Community 57 - "watchlist_state.dart"
Cohesion: 0.17
Nodes (8): alerts, copyWith, errorMessage, isSaved, props, savedPairSymbols, status, WatchlistStatus

### Community 60 - "Equatable"
Cohesion: 0.25
Nodes (7): PricePoint, MarketsState, OrderBookLevel, OrderBookSnapshot, OrderBookState, PriceAlert, WatchlistState

### Community 61 - "markets_usecases.dart"
Cohesion: 0.29
Nodes (5): call, GetMarketsUseCase, GetPriceSeriesUseCase, _repository, WatchMarketsUseCase

## Knowledge Gaps
- **348 isolated node(s):** `_searchController`, `createState`, `dispose`, `pair`, `isWatchlisted` (+343 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 485 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **9 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Win32Window` connect `Win32 Window Lifecycle` to `Windows Runner Core`, `Windows Plugin Registry`, `Win32 Handle Helpers`, `Win32 Point Helpers`, `Win32 Size Helpers`, `Win32 DPI & Display`, `Windows View Controller`?**
  _High betweenness centrality (0.071) - this node is a cross-community bridge._
- **What connects `_searchController`, `createState`, `dispose` to the rest of the system?**
  _348 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Apple Runner Delegates` be split into smaller, more focused modules?**
  _Cohesion score 0.07058823529411765 - nodes in this community are weakly interconnected._
- **Why does `WatchlistBloc` connect `quick_alert_sheet.dart` to `service_locator.dart`, `trade_page.dart`, `markets_page.dart`, `main.dart`, `OrderBookBloc`, `MarketsBloc`, `Equatable`?**
  _High betweenness centrality (0.033) - this node is a cross-community bridge._
- **Should `Windows Runner Core` be split into smaller, more focused modules?**
  _Cohesion score 0.12554112554112554 - nodes in this community are weakly interconnected._
- **Why does `FlutterWindow` connect `Windows View Controller` to `Windows Message Loop`, `Windows Runner Core`, `Windows Plugin Registry`, `Win32 Window Lifecycle`?**
  _High betweenness centrality (0.022) - this node is a cross-community bridge._
- **Should `Linux GTK Runner` be split into smaller, more focused modules?**
  _Cohesion score 0.08735632183908046 - nodes in this community are weakly interconnected._