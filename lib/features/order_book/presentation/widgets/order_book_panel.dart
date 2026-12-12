import 'package:flutter/material.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';
import 'package:pulsetrade/core/utils/formatters.dart';
import 'package:pulsetrade/core/widgets/terminal_widgets.dart';
import 'package:pulsetrade/features/order_book/domain/entities/order_book_entities.dart';

enum OrderBookLayout {
  split('Split'),
  stacked('Stacked');

  const OrderBookLayout(this.label);
  final String label;
}

/// Live Order Book card supporting both Split (side-by-side Bids/Asks)
/// and Stacked (Asks -> Spread -> Bids) terminal layouts with depth bars.
class OrderBookPanel extends StatefulWidget {
  const OrderBookPanel({
    required this.snapshot,
    this.errorMessage,
    super.key,
  });

  final OrderBookSnapshot? snapshot;
  final String? errorMessage;

  @override
  State<OrderBookPanel> createState() => _OrderBookPanelState();
}

class _OrderBookPanelState extends State<OrderBookPanel> {
  OrderBookLayout _layout = OrderBookLayout.split;

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.snapshot;

    return TerminalCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Book',
                      style: AppTypography.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (snapshot != null)
                      Text(
                        'Spread ${Formatters.price(snapshot.spread)} (${snapshot.spreadPercent.toStringAsFixed(3)}%)',
                        style: AppTypography.monoCaption(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _LayoutToggle(
                selected: _layout,
                onChanged: (next) => setState(() => _layout = next),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (widget.errorMessage != null && snapshot == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                widget.errorMessage!,
                style: AppTypography.textTheme.bodyMedium?.copyWith(
                  color: AppColors.bearish,
                ),
                textAlign: TextAlign.center,
              ),
            )
          else if (snapshot == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              ),
            )
          else if (_layout == OrderBookLayout.split)
            _SplitOrderBook(snapshot: snapshot)
          else
            _StackedOrderBook(snapshot: snapshot),
        ],
      ),
    );
  }
}

class _LayoutToggle extends StatelessWidget {
  const _LayoutToggle({
    required this.selected,
    required this.onChanged,
  });

  final OrderBookLayout selected;
  final ValueChanged<OrderBookLayout> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: OrderBookLayout.values.map((mode) {
          final isSelected = mode == selected;
          return InkWell(
            onTap: () => onChanged(mode),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.accentSoft
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                mode.label,
                style: AppTypography.monoCaption(
                  color: isSelected
                      ? AppColors.accent
                      : AppColors.textMuted,
                ).copyWith(
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SplitOrderBook extends StatelessWidget {
  const _SplitOrderBook({required this.snapshot});

  final OrderBookSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('QTY', style: AppTypography.textTheme.labelSmall),
                  Text('BID', style: AppTypography.textTheme.labelSmall),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('ASK', style: AppTypography.textTheme.labelSmall),
                  Text('QTY', style: AppTypography.textTheme.labelSmall),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...List.generate(snapshot.bids.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Expanded(
                  child: _DepthRow(
                    level: snapshot.bids[index],
                    isBid: true,
                    alignBarRight: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DepthRow(
                    level: snapshot.asks[index],
                    isBid: false,
                    alignBarRight: false,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _StackedOrderBook extends StatelessWidget {
  const _StackedOrderBook({required this.snapshot});

  final OrderBookSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final asksDesc = snapshot.asks.take(6).toList().reversed.toList();
    final bidsTop = snapshot.bids.take(6).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('PRICE', style: AppTypography.textTheme.labelSmall),
            Text('QUANTITY', style: AppTypography.textTheme.labelSmall),
          ],
        ),
        const SizedBox(height: 8),
        ...asksDesc.map(
          (level) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: _DepthRow(
              level: level,
              isBid: false,
              alignBarRight: true,
              priceFirst: true,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Mark ${Formatters.currency(snapshot.markPrice)}',
                style: AppTypography.monoPriceSmall(
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'Spread ${Formatters.price(snapshot.spread)}',
                style: AppTypography.monoCaption(),
              ),
            ],
          ),
        ),
        ...bidsTop.map(
          (level) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: _DepthRow(
              level: level,
              isBid: true,
              alignBarRight: true,
              priceFirst: true,
            ),
          ),
        ),
      ],
    );
  }
}

class _DepthRow extends StatelessWidget {
  const _DepthRow({
    required this.level,
    required this.isBid,
    required this.alignBarRight,
    this.priceFirst = false,
  });

  final OrderBookLevel level;
  final bool isBid;
  final bool alignBarRight;
  final bool priceFirst;

  @override
  Widget build(BuildContext context) {
    final priceColor = isBid ? AppColors.bullish : AppColors.bearish;
    final barColor = isBid ? AppColors.bullishDepth : AppColors.bearishDepth;

    final priceWidget = Flexible(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          Formatters.price(level.price),
          style: AppTypography.monoPriceSmall(color: priceColor),
        ),
      ),
    );
    final qtyWidget = Flexible(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          Formatters.quantity(level.size),
          style: AppTypography.monoPriceSmall(color: AppColors.textSecondary),
        ),
      ),
    );

    final children = priceFirst
        ? [priceWidget, qtyWidget]
        : isBid
            ? [qtyWidget, priceWidget]
            : [priceWidget, qtyWidget];

    return SizedBox(
      height: 24,
      child: Stack(
        alignment: alignBarRight ? Alignment.centerRight : Alignment.centerLeft,
        children: [
          FractionallySizedBox(
            widthFactor: level.depthRatio,
            child: Container(
              decoration: BoxDecoration(
                color: barColor,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}
