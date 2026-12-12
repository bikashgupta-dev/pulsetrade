import 'package:flutter/material.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';
import 'package:pulsetrade/core/utils/formatters.dart';
import 'package:pulsetrade/core/widgets/terminal_widgets.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';

/// Trade header card with pair switcher, live mark price, 24h stats,
/// watchlist star toggle, and "Set Price Alert" action button.
class PairHeaderCard extends StatelessWidget {
  const PairHeaderCard({
    required this.symbol,
    required this.pair,
    required this.isWatchlisted,
    required this.onSwitchPair,
    required this.onToggleWatchlist,
    required this.onSetAlert,
    super.key,
  });

  final String symbol;
  final MarketPair? pair;
  final bool isWatchlisted;
  final VoidCallback? onSwitchPair;
  final VoidCallback onToggleWatchlist;
  final VoidCallback? onSetAlert;

  @override
  Widget build(BuildContext context) {
    final displayPair = pair?.displayPair ?? symbol.replaceAll('-', ' / ');
    final priceColor = (pair?.isBullish ?? true)
        ? AppColors.bullish
        : AppColors.bearish;

    return TerminalCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Flexible(
                child: InkWell(
                  onTap: onSwitchPair,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHighlight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            displayPair,
                            style: AppTypography.textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textSecondary,
                          size: 18,
                        ),
                      ],
                    ),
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
              IconButton(
                tooltip: isWatchlisted
                    ? 'Remove from Watchlist'
                    : 'Save to Watchlist',
                onPressed: onToggleWatchlist,
                icon: Icon(
                  isWatchlisted
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: isWatchlisted ? AppColors.warning : AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    pair != null ? Formatters.currency(pair!.price) : '--',
                    style: AppTypography.monoPriceLarge(color: priceColor),
                  ),
                ),
              ),
              if (pair != null) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '24H H ${Formatters.price(pair!.high24h)}  L ${Formatters.price(pair!.low24h)}',
                        style: AppTypography.monoCaption(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '24H Vol ${Formatters.compactNumber(pair!.volume24hUsd, prefix: r'$')}',
                        style: AppTypography.monoCaption(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onSetAlert,
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.accentSoft,
                foregroundColor: AppColors.accent,
                side: const BorderSide(color: AppColors.accent, width: 1),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              icon: const Icon(Icons.notifications_active_outlined, size: 17),
              label: const Text(
                'Set Price Alert',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
