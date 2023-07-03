import 'package:json_annotation/json_annotation.dart';

import '../config/keys.dart';

part 'payment_order.g.dart';

@JsonSerializable()
class PaymentOrder {
  PaymentOrder(this.currency, {
    required this.id,
    required this.orderId,
    required this.amount,
    required this.key,
  });

  factory PaymentOrder.fromJson(Map<String, dynamic> json) => _$PaymentOrderFromJson(json);

  final int id;
  @JsonKey(name: Keys.orderId)
  final String orderId;
  final int amount;
  final String currency;
  final String key;

  Map<String, dynamic> toJson() => _$PaymentOrderToJson(this);

  @override
  String toString() {
    return 'PaymentOrder{id: $id, orderId: $orderId, amount: $amount, currency: $currency key: $key}';
  }
}
