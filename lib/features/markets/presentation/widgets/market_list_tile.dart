import 'package:flutter/material.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';
import 'package:pulsetrade/core/utils/formatters.dart';
import 'package:pulsetrade/core/widgets/terminal_widgets.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';

/// Market list row showing pair info, sparkline, tabular price, 24h change,
/// 24h volume, and a Watchlist star toggle.
class MarketListTile extends StatelessWidget {
  const MarketListTile({
    required this.pair,
    required this.isWatchlisted,
    required this.onTap,
    required this.onToggleWatchlist,
    super.key,
  });

  final MarketPair pair;
  final bool isWatchlisted;
  final VoidCallback onTap;
  final VoidCallback onToggleWatchlist;

  @override
  Widget build(BuildContext context) {
    final accent = pair.isBullish ? AppColors.bullish : AppColors.bearish;

    return TerminalCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Row(
        children: [
          IconButton(
            tooltip: isWatchlisted
                ? 'Remove ${pair.displayPair} from Watchlist'
                : 'Add ${pair.displayPair} to Watchlist',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            onPressed: onToggleWatchlist,
            icon: Icon(
              isWatchlisted ? Icons.star_rounded : Icons.star_outline_rounded,
              color: isWatchlisted ? AppColors.warning : AppColors.textMuted,
              size: 20,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: pair.baseAsset,
                    style: AppTypography.textTheme.titleMedium,
                    children: [
                      TextSpan(
                        text: '/${pair.quoteAsset}',
                        style: AppTypography.textTheme.titleMedium?.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  'Vol ${Formatters.compactNumber(pair.volume24hUsd, prefix: r'$')}',
                  style: AppTypography.monoCaption(),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 26,
              child: CustomPaint(
                painter: _SparklinePainter(
                  points: pair.sparkline,
                  color: accent,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: Column(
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
          ),
        ],
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.points,
    required this.color,
  });

  final List<double> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final minVal = points.reduce((a, b) => a < b ? a : b);
    final maxVal = points.reduce((a, b) => a > b ? a : b);
    final span = (maxVal - minVal).abs();
    final safeSpan = span == 0 ? 1.0 : span;

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final x = (i / (points.length - 1)) * size.width;
      final normY = (points[i] - minVal) / safeSpan;
      final y = size.height - (normY * (size.height - 4)) - 2;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.color != color;
  }
}
