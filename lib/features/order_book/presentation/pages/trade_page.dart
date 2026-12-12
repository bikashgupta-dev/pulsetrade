import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_bloc.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_state.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_bloc.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_event.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_state.dart';
import 'package:pulsetrade/features/order_book/presentation/widgets/order_book_panel.dart';
import 'package:pulsetrade/features/order_book/presentation/widgets/pair_header_card.dart';
import 'package:pulsetrade/features/order_book/presentation/widgets/pair_selector_sheet.dart';
import 'package:pulsetrade/features/order_book/presentation/widgets/price_chart_card.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_state.dart';
import 'package:pulsetrade/features/watchlist/presentation/widgets/quick_alert_sheet.dart';

class TradePage extends StatefulWidget {
  const TradePage({
    super.key,
    this.pairSymbol,
  });

  final String? pairSymbol;

  @override
  State<TradePage> createState() => _TradePageState();
}

class _TradePageState extends State<TradePage> {
  @override
  void initState() {
    super.initState();
    final initialPair = widget.pairSymbol;
    if (initialPair != null && initialPair.isNotEmpty) {
      context.read<OrderBookBloc>().add(OrderBookPairSelected(initialPair));
    }
  }

  @override
  void didUpdateWidget(covariant TradePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextPair = widget.pairSymbol;
    if (nextPair != null &&
        nextPair.isNotEmpty &&
        nextPair != oldWidget.pairSymbol) {
      context.read<OrderBookBloc>().add(OrderBookPairSelected(nextPair));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<OrderBookBloc, OrderBookState>(
          builder: (context, orderBookState) {
            return BlocBuilder<MarketsBloc, MarketsState>(
              builder: (context, marketsState) {
                final pair = _resolveActivePair(
                  marketsState.allMarkets,
                  orderBookState.selectedSymbol,
                );

                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                        child: BlocBuilder<WatchlistBloc, WatchlistState>(
                          buildWhen: (prev, curr) =>
                              prev.savedPairSymbols != curr.savedPairSymbols,
                          builder: (context, watchlistState) {
                            return PairHeaderCard(
                              symbol: orderBookState.selectedSymbol,
                              pair: pair,
                              isWatchlisted: watchlistState.isSaved(
                                orderBookState.selectedSymbol,
                              ),
                              onSwitchPair: marketsState.allMarkets.isEmpty
                                  ? null
                                  : () => showPairSelectorSheet(
                                        context,
                                        markets: marketsState.allMarkets,
                                        activeSymbol:
                                            orderBookState.selectedSymbol,
                                        onSelected: (symbol) => context
                                            .read<OrderBookBloc>()
                                            .add(OrderBookPairSelected(symbol)),
                                      ),
                              onToggleWatchlist: () =>
                                  context.read<WatchlistBloc>().add(
                                        WatchlistPairToggled(
                                          orderBookState.selectedSymbol,
                                        ),
                                      ),
                              onSetAlert: pair == null
                                  ? null
                                  : () => showQuickAlertSheet(
                                        context,
                                        pair: pair,
                                      ),
                            );
                          },
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: PriceChartCard(
                          pair: pair,
                          timeframe: orderBookState.timeframe,
                          series: orderBookState.priceSeries,
                          onTimeframeSelected: (tf) => context
                              .read<OrderBookBloc>()
                              .add(OrderBookTimeframeSelected(tf)),
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 12)),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        child: OrderBookPanel(
                          snapshot: orderBookState.snapshot,
                          errorMessage: orderBookState.errorMessage,
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  MarketPair? _resolveActivePair(List<MarketPair> markets, String symbol) {
    for (final m in markets) {
      if (m.symbol == symbol) return m;
    }
    return markets.isNotEmpty ? markets.first : null;
  }
}
