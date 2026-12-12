import 'package:flutter/material.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';
import 'package:pulsetrade/core/widgets/terminal_widgets.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';

/// Reusable search bar, category filter chips, and timeframe selector strip.
class MarketFilterBar extends StatelessWidget {
  const MarketFilterBar({
    required this.searchController,
    required this.searchQuery,
    required this.selectedFilter,
    required this.selectedTimeframe,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onFilterSelected,
    required this.onTimeframeSelected,
    super.key,
  });

  final TextEditingController searchController;
  final String searchQuery;
  final MarketFilter selectedFilter;
  final MarketTimeframe selectedTimeframe;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<MarketFilter> onFilterSelected;
  final ValueChanged<MarketTimeframe> onTimeframeSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            style: AppTypography.textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: 'Search symbols (e.g. BTCUSDT, ETHUSDT, SOLUSDT)...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.textMuted,
                size: 20,
              ),
              suffixIcon: searchQuery.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textMuted,
                        size: 18,
                      ),
                      onPressed: onClearSearch,
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: MarketFilter.values.map((filter) {
                      final selected = filter == selectedFilter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(filter.label),
                          selected: selected,
                          showCheckmark: false,
                          onSelected: (_) => onFilterSelected(filter),
                          backgroundColor: AppColors.surfaceElevated,
                          selectedColor: AppColors.accentSoft,
                          side: BorderSide(
                            color:
                                selected ? AppColors.accent : AppColors.border,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w500,
                            color: selected
                                ? AppColors.accent
                                : AppColors.textSecondary,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TimeframePills(
            selected: selectedTimeframe,
            onSelected: onTimeframeSelected,
          ),
        ],
      ),
    );
  }
}
