import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pulsetrade/core/di/service_locator.dart';
import 'package:pulsetrade/core/network/binance_ws_client.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_bloc.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_event.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_state.dart';
import 'package:pulsetrade/features/markets/presentation/widgets/market_filter_bar.dart';
import 'package:pulsetrade/features/markets/presentation/widgets/market_list_tile.dart';
import 'package:pulsetrade/features/markets/presentation/widgets/markets_empty_state.dart';
import 'package:pulsetrade/features/markets/presentation/widgets/markets_header.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_state.dart';

class MarketsPage extends StatefulWidget {
  const MarketsPage({super.key});

  @override
  State<MarketsPage> createState() => _MarketsPageState();
}

class _MarketsPageState extends State<MarketsPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final saved = context.read<WatchlistBloc>().state.savedPairSymbols.toSet();
    context.read<MarketsBloc>().add(MarketsWatchlistSynced(saved));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    _searchController.clear();
    final bloc = context.read<MarketsBloc>();
    bloc
      ..add(const MarketsSearchChanged(''))
      ..add(const MarketsFilterChanged(MarketFilter.all));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WatchlistBloc, WatchlistState>(
      listenWhen: (prev, curr) =>
          prev.savedPairSymbols != curr.savedPairSymbols,
      listener: (context, state) {
        context
            .read<MarketsBloc>()
            .add(MarketsWatchlistSynced(state.savedPairSymbols.toSet()));
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BlocBuilder<MarketsBloc, MarketsState>(
                buildWhen: (prev, curr) => prev.status != curr.status,
                builder: (context, state) {
                  if (!ServiceLocator.sl.isRegistered<BinanceWsClient>()) {
                    return MarketsHeader(
                      statusLabel: state.status == MarketsStatus.error
                          ? 'Stream Offline'
                          : 'Simulated Stream',
                      isConnected: state.status != MarketsStatus.error,
                    );
                  }
                  final wsClient = ServiceLocator.sl<BinanceWsClient>();
                  return StreamBuilder<WsConnectionState>(
                    initialData: wsClient.currentConnectionState,
                    stream: wsClient.connectionState,
                    builder: (context, snapshot) {
                      final wsState =
                          snapshot.data ?? WsConnectionState.connecting;
                      final label = switch (wsState) {
                        WsConnectionState.connected => 'Live Binance',
                        WsConnectionState.connecting => 'Connecting...',
                        WsConnectionState.reconnecting => 'Reconnecting...',
                        WsConnectionState.disconnected =>
                          state.status == MarketsStatus.error
                              ? 'Stream Offline'
                              : 'Live Binance',
                      };
                      return MarketsHeader(
                        statusLabel: label,
                        isConnected: wsState == WsConnectionState.connected ||
                            state.status == MarketsStatus.loaded,
                      );
                    },
                  );
                },
              ),
              BlocBuilder<MarketsBloc, MarketsState>(
                buildWhen: (prev, curr) =>
                    prev.searchQuery != curr.searchQuery ||
                    prev.filter != curr.filter ||
                    prev.timeframe != curr.timeframe,
                builder: (context, state) {
                  return MarketFilterBar(
                    searchController: _searchController,
                    searchQuery: state.searchQuery,
                    selectedFilter: state.filter,
                    selectedTimeframe: state.timeframe,
                    onSearchChanged: (value) => context
                        .read<MarketsBloc>()
                        .add(MarketsSearchChanged(value)),
                    onClearSearch: () {
                      _searchController.clear();
                      context
                          .read<MarketsBloc>()
                          .add(const MarketsSearchChanged(''));
                    },
                    onFilterSelected: (filter) => context
                        .read<MarketsBloc>()
                        .add(MarketsFilterChanged(filter)),
                    onTimeframeSelected: (tf) => context
                        .read<MarketsBloc>()
                        .add(MarketsTimeframeChanged(tf)),
                  );
                },
              ),
              const SizedBox(height: 12),
              const _MarketColumnHeaders(),
              const Divider(),
              Expanded(
                child: BlocBuilder<MarketsBloc, MarketsState>(
                  builder: (context, state) {
                    if (state.status == MarketsStatus.loading &&
                        state.allMarkets.isEmpty) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.accent,
                        ),
                      );
                    }

                    if (state.status == MarketsStatus.error &&
                        state.allMarkets.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                state.errorMessage ?? 'Unable to load markets.',
                                style:
                                    AppTypography.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.bearish,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton(
                                onPressed: () => context
                                    .read<MarketsBloc>()
                                    .add(const MarketsStarted()),
                                child: const Text('Retry Stream'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (state.filteredMarkets.isEmpty) {
                      return MarketsEmptyState(
                        filter: state.filter,
                        searchQuery: state.searchQuery,
                        onReset: _resetFilters,
                      );
                    }

                    return BlocBuilder<WatchlistBloc, WatchlistState>(
                      buildWhen: (prev, curr) =>
                          prev.savedPairSymbols != curr.savedPairSymbols,
                      builder: (context, watchlistState) {
                        return ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          itemCount: state.filteredMarkets.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final pair = state.filteredMarkets[index];
                            final saved = watchlistState.isSaved(pair.symbol);
                            return MarketListTile(
                              pair: pair,
                              isWatchlisted: saved,
                              onTap: () =>
                                  context.go('/trade?pair=${pair.symbol}'),
                              onToggleWatchlist: () => context
                                  .read<WatchlistBloc>()
                                  .add(WatchlistPairToggled(pair.symbol)),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MarketColumnHeaders extends StatelessWidget {
  const _MarketColumnHeaders();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(
              'PAIR / 24H VOL',
              style: AppTypography.textTheme.labelSmall,
            ),
          ),
          Expanded(
            flex: 2,
            child: Center(
              child: Text(
                'TREND',
                style: AppTypography.textTheme.labelSmall,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                'PRICE / 24H',
                style: AppTypography.textTheme.labelSmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
