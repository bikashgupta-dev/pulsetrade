import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';
import 'package:pulsetrade/core/utils/formatters.dart';
import 'package:pulsetrade/core/widgets/terminal_widgets.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_bloc.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_state.dart';
import 'package:pulsetrade/features/order_book/domain/entities/order_book_entities.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_bloc.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_event.dart';
import 'package:pulsetrade/features/order_book/presentation/bloc/order_book_state.dart';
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
                        child: _TradeHeader(
                          symbol: orderBookState.selectedSymbol,
                          pair: pair,
                          allMarkets: marketsState.allMarkets,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _PriceChartCard(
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
                        child: _OrderBookCard(
                          state: orderBookState,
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

class _TradeHeader extends StatelessWidget {
  const _TradeHeader({
    required this.symbol,
    required this.pair,
    required this.allMarkets,
  });

  final String symbol;
  final MarketPair? pair;
  final List<MarketPair> allMarkets;

  @override
  Widget build(BuildContext context) {
    final displayPair = pair?.displayPair ?? symbol.replaceAll('-', '/');
    final priceColor = (pair?.isBullish ?? true)
        ? AppColors.bullish
        : AppColors.bearish;

    return TerminalCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              InkWell(
                onTap: allMarkets.isEmpty
                    ? null
                    : () => _showPairSelector(context, allMarkets, symbol),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        displayPair,
                        style: AppTypography.textTheme.titleLarge,
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (pair != null)
                PriceChangeBadge(
                  changePercent: pair!.change24hPercent,
                  compact: true,
                ),
              const Spacer(),
              BlocBuilder<WatchlistBloc, WatchlistState>(
                builder: (context, watchlistState) {
                  final saved = watchlistState.isSaved(symbol);
                  return IconButton(
                    tooltip:
                        saved ? 'Remove from Watchlist' : 'Add to Watchlist',
                    onPressed: () => context
                        .read<WatchlistBloc>()
                        .add(WatchlistPairToggled(symbol)),
                    icon: Icon(
                      saved ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: saved ? AppColors.warning : AppColors.textMuted,
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Set Quick Alert',
                onPressed: pair == null
                    ? null
                    : () => showQuickAlertSheet(context, pair: pair!),
                icon: const Icon(
                  Icons.notifications_active_outlined,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                pair != null ? Formatters.currency(pair!.price) : '--',
                style: AppTypography.monoPriceLarge(color: priceColor),
              ),
              const Spacer(),
              if (pair != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '24H H ${Formatters.price(pair!.high24h)}  L ${Formatters.price(pair!.low24h)}',
                      style: AppTypography.monoCaption(),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '24H Vol ${Formatters.compactNumber(pair!.volume24hUsd, prefix: r'$')}',
                      style: AppTypography.monoCaption(),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showPairSelector(
    BuildContext context,
    List<MarketPair> markets,
    String activeSymbol,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Market Pair',
                  style: AppTypography.textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: markets.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (_, index) {
                      final item = markets[index];
                      final isSelected = item.symbol == activeSymbol;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        title: Text(
                          item.displayPair,
                          style: AppTypography.textTheme.titleMedium?.copyWith(
                            color: isSelected
                                ? AppColors.accent
                                : AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          item.name,
                          style: AppTypography.textTheme.bodySmall,
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              Formatters.currency(item.price),
                              style: AppTypography.monoPriceMedium(),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              Formatters.percentage(item.change24hPercent),
                              style: AppTypography.monoCaption(
                                color: item.isBullish
                                    ? AppColors.bullish
                                    : AppColors.bearish,
                              ),
                            ),
                          ],
                        ),
                        onTap: () {
                          context
                              .read<OrderBookBloc>()
                              .add(OrderBookPairSelected(item.symbol));
                          Navigator.of(context).pop();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PriceChartCard extends StatelessWidget {
  const _PriceChartCard({
    required this.pair,
    required this.timeframe,
    required this.series,
    required this.onTimeframeSelected,
  });

  final MarketPair? pair;
  final MarketTimeframe timeframe;
  final List<PricePoint> series;
  final ValueChanged<MarketTimeframe> onTimeframeSelected;

  @override
  Widget build(BuildContext context) {
    final isBullish = pair?.isBullish ?? true;
    final lineColor = isBullish ? AppColors.bullish : AppColors.bearish;

    return TerminalCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Price Action',
                style: AppTypography.textTheme.titleMedium,
              ),
              const Spacer(),
              TimeframePills(
                selected: timeframe,
                onSelected: onTimeframeSelected,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 190,
            child: series.length < 2
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  )
                : _buildChart(series, lineColor),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(List<PricePoint> points, Color lineColor) {
    final spots = points
        .map((p) => FlSpot(p.index.toDouble(), p.price))
        .toList(growable: false);
    final prices = points.map((p) => p.price);
    final minY = prices.reduce((a, b) => a < b ? a : b);
    final maxY = prices.reduce((a, b) => a > b ? a : b);
    final padding = ((maxY - minY).abs() * 0.12).clamp(0.0001, double.infinity);

    return LineChart(
      LineChartData(
        minY: minY - padding,
        maxY: maxY + padding,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => const FlLine(
            color: AppColors.borderSubtle,
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 64,
              getTitlesWidget: (value, meta) {
                if (value == meta.min || value == meta.max) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Text(
                    Formatters.price(value),
                    style: AppTypography.monoCaption(),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.surfaceHighlight,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                return LineTooltipItem(
                  Formatters.currency(spot.y),
                  AppTypography.monoPriceSmall(color: AppColors.textPrimary),
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.22,
            color: lineColor,
            barWidth: 2.2,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  lineColor.withValues(alpha: 0.28),
                  lineColor.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderBookCard extends StatelessWidget {
  const _OrderBookCard({required this.state});

  final OrderBookState state;

  @override
  Widget build(BuildContext context) {
    final snapshot = state.snapshot;

    return TerminalCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'Live Order Book',
                style: AppTypography.textTheme.titleMedium,
              ),
              const Spacer(),
              if (snapshot != null)
                Text(
                  'Spread ${Formatters.price(snapshot.spread)} (${snapshot.spreadPercent.toStringAsFixed(3)}%)',
                  style: AppTypography.monoCaption(color: AppColors.textSecondary),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('SIZE', style: AppTypography.textTheme.labelSmall),
                    Text('BID', style: AppTypography.textTheme.labelSmall),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('ASK', style: AppTypography.textTheme.labelSmall),
                    Text('SIZE', style: AppTypography.textTheme.labelSmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (snapshot == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              ),
            )
          else
            Column(
              children: List.generate(snapshot.bids.length, (index) {
                final bid = snapshot.bids[index];
                final ask = snapshot.asks[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: _DepthRow(
                          level: bid,
                          isBid: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DepthRow(
                          level: ask,
                          isBid: false,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}

class _DepthRow extends StatelessWidget {
  const _DepthRow({
    required this.level,
    required this.isBid,
  });

  final OrderBookLevel level;
  final bool isBid;

  @override
  Widget build(BuildContext context) {
    final priceColor = isBid ? AppColors.bullish : AppColors.bearish;
    final barColor = isBid ? AppColors.bullishDepth : AppColors.bearishDepth;

    return SizedBox(
      height: 24,
      child: Stack(
        alignment: isBid ? Alignment.centerRight : Alignment.centerLeft,
        children: [
          FractionallySizedBox(
            widthFactor: level.depthRatio,
            child: Container(
              decoration: BoxDecoration(
                color: barColor,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: isBid
                  ? [
                      Text(
                        Formatters.quantity(level.size),
                        style: AppTypography.monoPriceSmall(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        Formatters.price(level.price),
                        style: AppTypography.monoPriceSmall(color: priceColor),
                      ),
                    ]
                  : [
                      Text(
                        Formatters.price(level.price),
                        style: AppTypography.monoPriceSmall(color: priceColor),
                      ),
                      Text(
                        Formatters.quantity(level.size),
                        style: AppTypography.monoPriceSmall(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
            ),
          ),
        ],
      ),
    );
  }
}
