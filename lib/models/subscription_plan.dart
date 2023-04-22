import 'package:json_annotation/json_annotation.dart';

import '../config/keys.dart';

part 'subscription_plan.g.dart';

@JsonSerializable()
class SubscriptionPlan {
  SubscriptionPlan({
    required this.id,
    required this.name,
    required this.description,
    required this.features,
    required this.helpText1,
    required this.helpText2,
    required this.costPerMonth,
    required this.currency,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) => _$SubscriptionPlanFromJson(json);

  final int id;
  final String name;
  final String description;
  final List<String> features;
  @JsonKey(name: Keys.helpText1)
  final String helpText1;
  @JsonKey(name: Keys.helpText2)
  final String helpText2;
  @JsonKey(name: Keys.costPerMonth)
  final double costPerMonth;
  final String currency;

  Map<String, dynamic> toJson() => _$SubscriptionPlanToJson(this);

  String get planCostDisplay {
    if (costPerMonth == 0.0) {
      return 'Free';
    } else {
      return '$currency $costPerMonth';
    }
  }

  @override
  String toString() {
    return 'SubscriptionPlan{id: $id, name: $name, description: $description, features: $features, helpText1: $helpText1, helpText2: $helpText2, costPerMonth: $costPerMonth, currency: $currency}';
  }
}
