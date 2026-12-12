import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';
import 'package:pulsetrade/core/utils/formatters.dart';
import 'package:pulsetrade/core/widgets/terminal_widgets.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_bloc.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_state.dart';
import 'package:pulsetrade/features/watchlist/domain/entities/price_alert.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_state.dart';
import 'package:pulsetrade/features/watchlist/presentation/widgets/quick_alert_sheet.dart';

class WatchlistPage extends StatelessWidget {
  const WatchlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<WatchlistBloc, WatchlistState>(
          builder: (context, watchlistState) {
            return BlocBuilder<MarketsBloc, MarketsState>(
              builder: (context, marketsState) {
                final marketsBySymbol = {
                  for (final pair in marketsState.allMarkets) pair.symbol: pair,
                };

                final savedPairs = watchlistState.savedPairSymbols
                    .map((symbol) => marketsBySymbol[symbol])
                    .whereType<MarketPair>()
                    .toList(growable: false);

                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Watchlist',
                                  style: AppTypography.textTheme.headlineSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Saved Pairs & Active Price Alerts',
                                  style: AppTypography.textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const Spacer(),
                            if (marketsState.allMarkets.isNotEmpty)
                              FilledButton.icon(
                                onPressed: () => showQuickAlertSheet(
                                  context,
                                  pair: savedPairs.isNotEmpty
                                      ? savedPairs.first
                                      : marketsState.allMarkets.first,
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.accentSoft,
                                  foregroundColor: AppColors.accent,
                                  side: const BorderSide(
                                    color: AppColors.accent,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                                icon: const Icon(Icons.add_alert_rounded, size: 16),
                                label: const Text(
                                  'New Alert',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                        child: Text(
                          'SAVED PAIRS (${watchlistState.savedPairSymbols.length})',
                          style: AppTypography.textTheme.labelSmall,
                        ),
                      ),
                    ),
                    if (savedPairs.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: TerminalCard(
                            child: Text(
                              'No saved pairs yet. Star any pair on the Trade screen to pin it here.',
                              style: AppTypography.textTheme.bodyMedium,
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverList.separated(
                          itemCount: savedPairs.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final pair = savedPairs[index];
                            return _SavedPairCard(pair: pair);
                          },
                        ),
                      ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                        child: Text(
                          'PRICE ALERTS (${watchlistState.alerts.length})',
                          style: AppTypography.textTheme.labelSmall,
                        ),
                      ),
                    ),
                    if (watchlistState.alerts.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          child: TerminalCard(
                            child: Text(
                              'No active price alerts. Tap New Alert or use the bell icon on Trade.',
                              style: AppTypography.textTheme.bodyMedium,
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        sliver: SliverList.separated(
                          itemCount: watchlistState.alerts.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final alert = watchlistState.alerts[index];
                            final livePair = marketsBySymbol[alert.pairSymbol];
                            return _AlertCard(
                              alert: alert,
                              livePair: livePair,
                            );
                          },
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
}

class _SavedPairCard extends StatelessWidget {
  const _SavedPairCard({required this.pair});

  final MarketPair pair;

  @override
  Widget build(BuildContext context) {
    return TerminalCard(
      onTap: () => context.go('/trade?pair=${pair.symbol}'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => context
                .read<WatchlistBloc>()
                .add(WatchlistPairToggled(pair.symbol)),
            icon: const Icon(
              Icons.star_rounded,
              color: AppColors.warning,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pair.displayPair,
                  style: AppTypography.textTheme.titleMedium,
                ),
                Text(
                  pair.name,
                  style: AppTypography.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Formatters.currency(pair.price),
                style: AppTypography.monoPriceMedium(),
              ),
              const SizedBox(height: 4),
              PriceChangeBadge(
                changePercent: pair.change24hPercent,
                compact: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({
    required this.alert,
    required this.livePair,
  });

  final PriceAlert alert;
  final MarketPair? livePair;

  @override
  Widget build(BuildContext context) {
    final isAbove = alert.condition == AlertCondition.above;
    final badgeColor = isAbove ? AppColors.bullish : AppColors.bearish;
    final currentPrice = livePair?.price;
    final distancePct = (currentPrice != null && currentPrice > 0)
        ? ((alert.targetPrice - currentPrice) / currentPrice) * 100
        : null;

    return TerminalCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: badgeColor.withValues(alpha: 0.4)),
            ),
            child: Text(
              alert.condition.label.toUpperCase(),
              style: AppTypography.monoCaption(color: badgeColor)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${alert.pairSymbol.replaceAll('-', '/')} · ${Formatters.currency(alert.targetPrice)}',
                  style: AppTypography.monoPriceMedium(
                    color: alert.isActive
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  distancePct == null
                      ? 'Alert rule'
                      : 'Spot ${Formatters.currency(currentPrice!)} (${Formatters.percentage(distancePct)})',
                  style: AppTypography.monoCaption(),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: alert.isActive,
            activeTrackColor: AppColors.accent,
            onChanged: (_) => context
                .read<WatchlistBloc>()
                .add(WatchlistAlertToggled(alert.id)),
          ),
          IconButton(
            tooltip: 'Delete Alert',
            onPressed: () => context
                .read<WatchlistBloc>()
                .add(WatchlistAlertDeleted(alert.id)),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.textMuted,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
