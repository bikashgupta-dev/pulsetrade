import 'package:flutter/material.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';

/// Top terminal header showing the app title and live stream status pill.
class MarketsHeader extends StatelessWidget {
  const MarketsHeader({
    super.key,
    this.statusLabel = 'Simulated Stream',
    this.isConnected = true,
  });

  final String statusLabel;
  final bool isConnected;

  @override
  Widget build(BuildContext context) {
    final pillColor = isConnected ? AppColors.bullish : AppColors.bearish;
    final pillBackground =
        isConnected ? AppColors.bullishSoft : AppColors.bearishSoft;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PulseTrade',
                  style: AppTypography.textTheme.headlineSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Spot Markets & Perpetual Liquidity',
                  style: AppTypography.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: pillBackground,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: pillColor.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: pillColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  statusLabel,
                  style: AppTypography.monoCaption(color: pillColor).copyWith(
                    fontWeight: FontWeight.w700,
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
