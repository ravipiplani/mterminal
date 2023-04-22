part of 'payment_bloc.dart';

abstract class PaymentEvent {}

class UninitializedEvent extends PaymentEvent {}

class CreatePaymentOrderEvent extends PaymentEvent {
  CreatePaymentOrderEvent({required this.subscriptionPlanId});

  final int subscriptionPlanId;

  List<Object> get props => [subscriptionPlanId];
}

class VerifyPaymentEvent extends PaymentEvent {
  VerifyPaymentEvent({required this.data});

  final Map<String, dynamic> data;

  List<Object> get props => [data];
}
