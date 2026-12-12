import 'package:flutter/material.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';
import 'package:pulsetrade/core/utils/formatters.dart';
import 'package:pulsetrade/core/widgets/terminal_widgets.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';

/// Swipeable favorited trading pair row with quick tap-to-trade navigation.
class WatchlistPairTile extends StatelessWidget {
  const WatchlistPairTile({
    required this.pair,
    required this.onTap,
    required this.onRemove,
    super.key,
  });

  final MarketPair pair;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('watchlist-pair-${pair.symbol}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: AppColors.bearishSoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.bearish.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Remove',
              style: AppTypography.textTheme.labelMedium?.copyWith(
                color: AppColors.bearish,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.bearish,
              size: 20,
            ),
          ],
        ),
      ),
      child: TerminalCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            const Icon(
              Icons.star_rounded,
              color: AppColors.warning,
              size: 20,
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
                  const SizedBox(height: 2),
                  Text(
                    '${pair.name} · Vol ${Formatters.compactNumber(pair.volume24hUsd, prefix: r'$')}',
                    style: AppTypography.textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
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
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
