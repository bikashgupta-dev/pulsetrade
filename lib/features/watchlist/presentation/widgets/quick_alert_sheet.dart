import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pulsetrade/core/theme/app_colors.dart';
import 'package:pulsetrade/core/theme/app_typography.dart';
import 'package:pulsetrade/core/utils/formatters.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';
import 'package:pulsetrade/features/watchlist/domain/entities/price_alert.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:pulsetrade/features/watchlist/presentation/bloc/watchlist_event.dart';

/// Opens the quick price-alert creation modal bottom sheet.
Future<void> showQuickAlertSheet(
  BuildContext context, {
  required MarketPair pair,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => BlocProvider.value(
      value: context.read<WatchlistBloc>(),
      child: QuickAlertSheet(pair: pair),
    ),
  );
}

class QuickAlertSheet extends StatefulWidget {
  const QuickAlertSheet({
    required this.pair,
    super.key,
  });

  final MarketPair pair;

  @override
  State<QuickAlertSheet> createState() => _QuickAlertSheetState();
}

class _QuickAlertSheetState extends State<QuickAlertSheet> {
  late final TextEditingController _priceController;
  AlertCondition _condition = AlertCondition.above;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final suggested = widget.pair.price * 1.02;
    _priceController = TextEditingController(
      text: suggested >= 10
          ? suggested.toStringAsFixed(2)
          : suggested.toStringAsFixed(4),
    );
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  void _applyPreset(double multiplier, AlertCondition condition) {
    final target = widget.pair.price * multiplier;
    setState(() {
      _condition = condition;
      _validationError = null;
      _priceController.text = target >= 10
          ? target.toStringAsFixed(2)
          : target.toStringAsFixed(4);
    });
  }

  void _submit() {
    final parsed = double.tryParse(_priceController.text.replaceAll(',', ''));
    if (parsed == null || parsed <= 0) {
      setState(() {
        _validationError = 'Enter a valid target price above 0.';
      });
      return;
    }

    context.read<WatchlistBloc>().add(
          WatchlistAlertCreated(
            pairSymbol: widget.pair.symbol,
            targetPrice: parsed,
            condition: _condition,
          ),
        );

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Alert set: ${widget.pair.displayPair} ${_condition.label.toLowerCase()} ${Formatters.currency(parsed)}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'Quick Price Alert',
                style: AppTypography.textTheme.titleLarge,
              ),
              const Spacer(),
              Text(
                '${widget.pair.displayPair} · ${Formatters.currency(widget.pair.price)}',
                style: AppTypography.monoPriceSmall(color: AppColors.accent),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: AlertCondition.values.map((cond) {
              final selected = cond == _condition;
              final color = cond == AlertCondition.above
                  ? AppColors.bullish
                  : AppColors.bearish;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: cond == AlertCondition.above ? 6 : 0,
                    left: cond == AlertCondition.below ? 6 : 0,
                  ),
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() => _condition = cond),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: selected
                          ? color.withValues(alpha: 0.14)
                          : AppColors.surfaceElevated,
                      side: BorderSide(
                        color: selected ? color : AppColors.border,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: Icon(
                      cond == AlertCondition.above
                          ? Icons.trending_up_rounded
                          : Icons.trending_down_rounded,
                      size: 18,
                      color: selected ? color : AppColors.textMuted,
                    ),
                    label: Text(
                      'Cross ${cond.label}',
                      style: TextStyle(
                        color: selected ? color : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _priceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: AppTypography.monoPriceMedium(),
            decoration: InputDecoration(
              labelText: 'Target Price (USDT)',
              labelStyle: AppTypography.textTheme.bodyMedium,
              prefixText: r'$ ',
              prefixStyle: AppTypography.monoPriceMedium(
                color: AppColors.textMuted,
              ),
              errorText: _validationError,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _PresetChip(
                label: '-5%',
                onTap: () => _applyPreset(0.95, AlertCondition.below),
              ),
              const SizedBox(width: 8),
              _PresetChip(
                label: '-2%',
                onTap: () => _applyPreset(0.98, AlertCondition.below),
              ),
              const SizedBox(width: 8),
              _PresetChip(
                label: '+2%',
                onTap: () => _applyPreset(1.02, AlertCondition.above),
              ),
              const SizedBox(width: 8),
              _PresetChip(
                label: '+5%',
                onTap: () => _applyPreset(1.05, AlertCondition.above),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _submit,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.background,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Create Price Alert',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            label,
            style: AppTypography.monoCaption(color: AppColors.textSecondary),
          ),
        ),
      ),
    );
  }
}
