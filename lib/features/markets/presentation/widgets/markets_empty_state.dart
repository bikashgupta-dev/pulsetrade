import 'package:flutter/material.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';
import 'package:pulsetrade/core/widgets/terminal_widgets.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';

/// Graceful empty state displayed when search or category filters yield no pairs.
class MarketsEmptyState extends StatelessWidget {
  const MarketsEmptyState({
    required this.filter,
    required this.searchQuery,
    required this.onReset,
    super.key,
  });

  final MarketFilter filter;
  final String searchQuery;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final isWatchlistFilter = filter == MarketFilter.watchlist &&
        searchQuery.isEmpty;

    final title = isWatchlistFilter
        ? 'No Watchlisted Pairs'
        : 'No Matching Pairs';
    final subtitle = isWatchlistFilter
        ? 'Tap the star icon on any market row to add pairs to your Watchlist.'
        : 'No symbols matched "$searchQuery". Try BTCUSDT, ETHUSDT, SOLUSDT, or BNBUSDT.';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: TerminalCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isWatchlistFilter
                    ? Icons.star_outline_rounded
                    : Icons.search_off_rounded,
                size: 36,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: AppTypography.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: AppTypography.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: onReset,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.accent,
                  side: const BorderSide(color: AppColors.accent),
                ),
                child: const Text('Show All Markets'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
