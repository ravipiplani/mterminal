import 'package:json_annotation/json_annotation.dart';

import '../config/keys.dart';
import 'subscription_plan.dart';

part 'license.g.dart';

@JsonSerializable()
class License {
  License({required this.id, required this.subscriptionPlan, required this.startDate, required this.endDate, required this.isMonthly});

  factory License.fromJson(Map<String, dynamic> json) => _$LicenseFromJson(json);

  final int id;
  @JsonKey(name: Keys.subscriptionPlan)
  final SubscriptionPlan subscriptionPlan;
  @JsonKey(name: Keys.startDate)
  final DateTime startDate;
  @JsonKey(name: Keys.endDate)
  final DateTime? endDate;
  @JsonKey(name: Keys.isMonthly)
  final bool isMonthly;

  Map<String, dynamic> toJson() => _$LicenseToJson(this);

  @override
  String toString() {
    return 'License{id: $id, subscriptionPlan: $subscriptionPlan, startDate: $startDate, endDate: $endDate, isMonthly: $isMonthly}';
  }
}
