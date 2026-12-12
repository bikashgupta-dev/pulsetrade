import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';
import 'package:pulsetrade/core/utils/formatters.dart';
import 'package:pulsetrade/core/widgets/terminal_widgets.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';

/// Interactive price chart card powered by [LineChart] with timeframe pills
/// and live touch/hover price & timestamp readout.
class PriceChartCard extends StatefulWidget {
  const PriceChartCard({
    required this.pair,
    required this.timeframe,
    required this.series,
    required this.onTimeframeSelected,
    super.key,
  });

  final MarketPair? pair;
  final MarketTimeframe timeframe;
  final List<PricePoint> series;
  final ValueChanged<MarketTimeframe> onTimeframeSelected;

  @override
  State<PriceChartCard> createState() => _PriceChartCardState();
}

class _PriceChartCardState extends State<PriceChartCard> {
  PricePoint? _touchedPoint;

  @override
  void didUpdateWidget(covariant PriceChartCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pair?.symbol != widget.pair?.symbol ||
        oldWidget.timeframe != widget.timeframe) {
      _touchedPoint = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBullish = widget.pair?.isBullish ?? true;
    final lineColor = isBullish ? AppColors.bullish : AppColors.bearish;
    final activePoint = _touchedPoint ??
        (widget.series.isNotEmpty ? widget.series.last : null);

    return TerminalCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Price Action',
                  style: AppTypography.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 0,
                child: TimeframePills(
                  selected: widget.timeframe,
                  onSelected: widget.onTimeframeSelected,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            activePoint == null
                ? 'Touch chart to inspect levels'
                : '${Formatters.currency(activePoint.price)} · ${_formatTimestamp(activePoint.timestamp)}',
            style: AppTypography.monoCaption(
              color: _touchedPoint != null
                  ? AppColors.accent
                  : AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 200,
            child: widget.series.length < 2
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  )
                : _buildChart(widget.series, lineColor),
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
              reservedSize: 66,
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
          handleBuiltInTouches: true,
          touchCallback: (event, response) {
            if (!event.isInterestedForInteractions ||
                response == null ||
                response.lineBarSpots == null ||
                response.lineBarSpots!.isEmpty) {
              if (_touchedPoint != null) {
                setState(() => _touchedPoint = null);
              }
              return;
            }
            final idx = response.lineBarSpots!.first.spotIndex;
            if (idx >= 0 && idx < points.length) {
              setState(() => _touchedPoint = points[idx]);
            }
          },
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

  String _formatTimestamp(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}
