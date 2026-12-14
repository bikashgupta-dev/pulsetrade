import 'package:equatable/equatable.dart';

/// Trigger direction for a user price alert.
enum AlertCondition {
  above('Above'),
  below('Below');

  const AlertCondition(this.label);
  final String label;

  static AlertCondition fromName(String value) {
    return AlertCondition.values.firstWhere(
      (c) => c.name == value,
      orElse: () => AlertCondition.above,
    );
  }
}

/// Persisted price alert rule for a market pair.
class PriceAlert extends Equatable {
  const PriceAlert({
    required this.id,
    required this.pairSymbol,
    required this.targetPrice,
    required this.condition,
    required this.isActive,
    required this.createdAt,
    this.isTriggered = false,
  });

  final String id;
  final String pairSymbol;
  final double targetPrice;
  final AlertCondition condition;
  final bool isActive;
  final DateTime createdAt;
  final bool isTriggered;

  PriceAlert copyWith({
    double? targetPrice,
    AlertCondition? condition,
    bool? isActive,
    bool? isTriggered,
  }) {
    return PriceAlert(
      id: id,
      pairSymbol: pairSymbol,
      targetPrice: targetPrice ?? this.targetPrice,
      condition: condition ?? this.condition,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      isTriggered: isTriggered ?? this.isTriggered,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pairSymbol': pairSymbol,
      'targetPrice': targetPrice,
      'condition': condition.name,
      'isActive': isActive,
      'isTriggered': isTriggered,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PriceAlert.fromJson(Map<dynamic, dynamic> json) {
    return PriceAlert(
      id: json['id'] as String,
      pairSymbol: json['pairSymbol'] as String,
      targetPrice: (json['targetPrice'] as num).toDouble(),
      condition: AlertCondition.fromName(json['condition'] as String),
      isActive: json['isActive'] as bool? ?? true,
      isTriggered: json['isTriggered'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        pairSymbol,
        targetPrice,
        condition,
        isActive,
        isTriggered,
        createdAt,
      ];
}
