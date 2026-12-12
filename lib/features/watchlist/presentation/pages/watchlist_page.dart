import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_bloc.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_state.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_state.dart';
import 'package:pulsetrade/features/watchlist/presentation/widgets/price_alert_tile.dart';
import 'package:pulsetrade/features/watchlist/presentation/widgets/quick_alert_sheet.dart';
import 'package:pulsetrade/features/watchlist/presentation/widgets/watchlist_empty_state.dart';
import 'package:pulsetrade/features/watchlist/presentation/widgets/watchlist_pair_tile.dart';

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
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Watchlist',
                                    style: AppTypography.textTheme.headlineSmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Saved Pairs & Active Price Alerts',
                                    style: AppTypography.textTheme.bodySmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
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
                                icon: const Icon(
                                  Icons.add_alert_rounded,
                                  size: 16,
                                ),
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
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'FAVORITED PAIRS (${savedPairs.length})',
                                style: AppTypography.textTheme.labelSmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (savedPairs.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Swipe left to remove',
                                  style: AppTypography.textTheme.bodySmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (savedPairs.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: WatchlistEmptyState(
                            icon: Icons.star_outline_rounded,
                            title: 'No favorited pairs',
                            message:
                                'Star pairs in Markets or Trade to pin them here.',
                            actionLabel: 'Browse',
                            onAction: () => context.go('/markets'),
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
                            return WatchlistPairTile(
                              pair: pair,
                              onTap: () =>
                                  context.go('/trade?pair=${pair.symbol}'),
                              onRemove: () {
                                context.read<WatchlistBloc>().add(
                                      WatchlistPairToggled(pair.symbol),
                                    );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Removed ${pair.displayPair} from Watchlist',
                                    ),
                                  ),
                                );
                              },
                            );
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
                          child: WatchlistEmptyState(
                            icon: Icons.notifications_none_rounded,
                            title: 'No price alerts configured',
                            message:
                                'Set Above or Below triggers on any trading pair.',
                            actionLabel: marketsState.allMarkets.isEmpty
                                ? null
                                : 'Add Alert',
                            onAction: marketsState.allMarkets.isEmpty
                                ? null
                                : () => showQuickAlertSheet(
                                      context,
                                      pair: savedPairs.isNotEmpty
                                          ? savedPairs.first
                                          : marketsState.allMarkets.first,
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
                            return PriceAlertTile(
                              alert: alert,
                              livePair: livePair,
                              onToggle: () => context
                                  .read<WatchlistBloc>()
                                  .add(WatchlistAlertToggled(alert.id)),
                              onDelete: () => context
                                  .read<WatchlistBloc>()
                                  .add(WatchlistAlertDeleted(alert.id)),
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
