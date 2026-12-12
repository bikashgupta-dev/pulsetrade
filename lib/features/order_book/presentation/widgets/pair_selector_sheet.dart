import 'package:flutter/material.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';
import 'package:pulsetrade/core/utils/formatters.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';

/// Modal bottom sheet allowing the user to switch the active trading pair.
Future<void> showPairSelectorSheet(
  BuildContext context, {
  required List<MarketPair> markets,
  required String activeSymbol,
  required ValueChanged<String> onSelected,
}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Select Trading Pair',
                style: AppTypography.textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: markets.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (_, index) {
                    final item = markets[index];
                    final isSelected = item.symbol == activeSymbol;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      title: Text(
                        item.displayPair,
                        style: AppTypography.textTheme.titleMedium?.copyWith(
                          color: isSelected
                              ? AppColors.accent
                              : AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        '${item.name} · Vol ${Formatters.compactNumber(item.volume24hUsd, prefix: r'$')}',
                        style: AppTypography.textTheme.bodySmall,
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            Formatters.currency(item.price),
                            style: AppTypography.monoPriceMedium(),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            Formatters.percentage(item.change24hPercent),
                            style: AppTypography.monoCaption(
                              color: item.isBullish
                                  ? AppColors.bullish
                                  : AppColors.bearish,
                            ),
                          ),
                        ],
                      ),
                      onTap: () {
                        onSelected(item.symbol);
                        Navigator.of(sheetContext).pop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
