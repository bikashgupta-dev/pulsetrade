import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';
import 'package:pulsetrade/core/utils/formatters.dart';
import 'package:pulsetrade/core/widgets/terminal_widgets.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_bloc.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_event.dart';
import 'package:pulsetrade/features/markets/presentation/bloc/markets_state.dart';

class MarketsPage extends StatefulWidget {
  const MarketsPage({super.key});

  @override
  State<MarketsPage> createState() => _MarketsPageState();
}

class _MarketsPageState extends State<MarketsPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _MarketsHeader(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                onChanged: (value) =>
                    context.read<MarketsBloc>().add(MarketsSearchChanged(value)),
                style: AppTypography.textTheme.bodyLarge,
                decoration: InputDecoration(
                  hintText: 'Search pair or asset (e.g. BTC, SOL)...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                  suffixIcon: BlocBuilder<MarketsBloc, MarketsState>(
                    buildWhen: (prev, curr) =>
                        prev.searchQuery != curr.searchQuery,
                    builder: (context, state) {
                      if (state.searchQuery.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textMuted,
                          size: 18,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          context
                              .read<MarketsBloc>()
                              .add(const MarketsSearchChanged(''));
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            BlocBuilder<MarketsBloc, MarketsState>(
              buildWhen: (prev, curr) =>
                  prev.filter != curr.filter ||
                  prev.timeframe != curr.timeframe,
              builder: (context, state) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: MarketFilter.values.map((filter) {
                          final selected = filter == state.filter;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(filter.label),
                              selected: selected,
                              showCheckmark: false,
                              onSelected: (_) => context
                                  .read<MarketsBloc>()
                                  .add(MarketsFilterChanged(filter)),
                              backgroundColor: AppColors.surfaceElevated,
                              selectedColor: AppColors.accentSoft,
                              side: BorderSide(
                                color: selected
                                    ? AppColors.accent
                                    : AppColors.border,
                              ),
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: selected
                                    ? AppColors.accent
                                    : AppColors.textSecondary,
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      TimeframePills(
                        selected: state.timeframe,
                        onSelected: (tf) => context
                            .read<MarketsBloc>()
                            .add(MarketsTimeframeChanged(tf)),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            const _MarketColumnHeaders(),
            const Divider(),
            Expanded(
              child: BlocBuilder<MarketsBloc, MarketsState>(
                builder: (context, state) {
                  if (state.status == MarketsStatus.loading &&
                      state.allMarkets.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.accent,
                      ),
                    );
                  }

                  if (state.status == MarketsStatus.error &&
                      state.allMarkets.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          state.errorMessage ?? 'Unable to load markets.',
                          style: AppTypography.textTheme.bodyMedium?.copyWith(
                            color: AppColors.bearish,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  if (state.filteredMarkets.isEmpty) {
                    return Center(
                      child: Text(
                        'No matching pairs found.',
                        style: AppTypography.textTheme.bodyMedium,
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: state.filteredMarkets.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final pair = state.filteredMarkets[index];
                      return _MarketRow(
                        pair: pair,
                        timeframe: state.timeframe,
                        onTap: () => context.go('/trade?pair=${pair.symbol}'),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MarketsHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PulseTrade',
                style: AppTypography.textTheme.headlineSmall,
              ),
              const SizedBox(height: 2),
              Text(
                'Spot Perpetuals & Live Liquidity',
                style: AppTypography.textTheme.bodySmall,
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.bullishSoft,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.bullish.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.bullish,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'LIVE',
                  style: AppTypography.monoCaption(color: AppColors.bullish)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MarketColumnHeaders extends StatelessWidget {
  const _MarketColumnHeaders();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(
              'PAIR / 24H VOL',
              style: AppTypography.textTheme.labelSmall,
            ),
          ),
          Expanded(
            flex: 2,
            child: Center(
              child: Text(
                'TREND',
                style: AppTypography.textTheme.labelSmall,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                'PRICE / 24H',
                style: AppTypography.textTheme.labelSmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MarketRow extends StatelessWidget {
  const _MarketRow({
    required this.pair,
    required this.timeframe,
    required this.onTap,
  });

  final MarketPair pair;
  final MarketTimeframe timeframe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = pair.isBullish ? AppColors.bullish : AppColors.bearish;

    return TerminalCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHighlight,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: AppColors.border),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    pair.baseAsset,
                    style: AppTypography.monoCaption(
                      color: AppColors.textPrimary,
                    ).copyWith(fontWeight: FontWeight.w700, fontSize: 10),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pair.displayPair,
                        style: AppTypography.textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Vol ${Formatters.compactNumber(pair.volume24hUsd, prefix: r'$')} · ${timeframe.label}',
                        style: AppTypography.monoCaption(),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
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
