import 'package:flutter/material.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';
import 'package:pulsetrade/core/utils/formatters.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';

/// Bordered dark terminal container used across cards and panels.
class TerminalCard extends StatelessWidget {
  const TerminalCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(14),
    this.color = AppColors.surfaceElevated,
    this.borderColor = AppColors.border,
    this.borderRadius = 12,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: child,
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: content,
      ),
    );
  }
}

/// Compact pill displaying a signed percentage change in bullish/bearish color.
class PriceChangeBadge extends StatelessWidget {
  const PriceChangeBadge({
    required this.changePercent,
    super.key,
    this.compact = false,
  });

  final double changePercent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isPositive = changePercent >= 0;
    final foreground = isPositive ? AppColors.bullish : AppColors.bearish;
    final background =
        isPositive ? AppColors.bullishSoft : AppColors.bearishSoft;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: foreground.withValues(alpha: 0.35), width: 0.8),
      ),
      child: Text(
        Formatters.percentage(changePercent),
        style: AppTypography.monoPriceSmall(color: foreground).copyWith(
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Horizontal selector strip for chart and market timeframes.
class TimeframePills extends StatelessWidget {
  const TimeframePills({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final MarketTimeframe selected;
  final ValueChanged<MarketTimeframe> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: MarketTimeframe.values.map((tf) {
          final isSelected = tf == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              onTap: () => onSelected(tf),
              borderRadius: BorderRadius.circular(7),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.accentSoft
                      : AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: isSelected ? AppColors.accent : AppColors.border,
                    width: 1,
                  ),
                ),
                child: Text(
                  tf.label,
                  style: AppTypography.monoCaption(
                    color: isSelected
                        ? AppColors.accent
                        : AppColors.textSecondary,
                  ).copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
