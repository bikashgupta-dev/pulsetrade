import 'package:flutter/material.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';
import 'package:pulsetrade/core/utils/formatters.dart';
import 'package:pulsetrade/core/widgets/terminal_widgets.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/watchlist/domain/entities/price_alert.dart';

/// Card displaying a configured price alert rule, target condition, live status
/// badge, active toggle switch, and delete action.
class PriceAlertTile extends StatelessWidget {
  const PriceAlertTile({
    required this.alert,
    required this.livePair,
    required this.onToggle,
    required this.onDelete,
    super.key,
  });

  final PriceAlert alert;
  final MarketPair? livePair;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isAbove = alert.condition == AlertCondition.above;
    final conditionColor = isAbove ? AppColors.bullish : AppColors.bearish;
    final currentPrice = livePair?.price;

    final isTriggered = alert.isTriggered ||
        (alert.isActive &&
            currentPrice != null &&
            ((isAbove && currentPrice >= alert.targetPrice) ||
                (!isAbove && currentPrice <= alert.targetPrice)));

    final statusLabel = !alert.isActive
        ? 'PAUSED'
        : isTriggered
            ? 'TRIGGERED'
            : 'ACTIVE';
    final statusColor = !alert.isActive
        ? AppColors.textMuted
        : isTriggered
            ? AppColors.warning
            : AppColors.accent;

    final distancePct = (currentPrice != null && currentPrice > 0)
        ? ((alert.targetPrice - currentPrice) / currentPrice) * 100
        : null;

    return TerminalCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: conditionColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: conditionColor.withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              alert.condition.label.toUpperCase(),
              style: AppTypography.monoCaption(color: conditionColor).copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${alert.pairSymbol.replaceAll('-', ' / ')} · ${Formatters.currency(alert.targetPrice)}',
                        style: AppTypography.monoPriceMedium(
                          color: alert.isActive
                              ? AppColors.textPrimary
                              : AppColors.textMuted,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        statusLabel,
                        style: AppTypography.monoCaption(color: statusColor)
                            .copyWith(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  distancePct == null
                      ? 'Monitoring target'
                      : 'Spot ${Formatters.currency(currentPrice!)} (${Formatters.percentage(distancePct)} to target)',
                  style: AppTypography.monoCaption(),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: alert.isActive,
            activeTrackColor: AppColors.accent,
            onChanged: (_) => onToggle(),
          ),
          IconButton(
            tooltip: 'Delete Alert',
            onPressed: onDelete,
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
