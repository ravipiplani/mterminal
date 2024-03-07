part of 'payment_bloc.dart';

abstract class PaymentEvent {}

class UninitializedEvent extends PaymentEvent {}

class CreatePaymentOrderEvent extends PaymentEvent {
  CreatePaymentOrderEvent({this.invoiceId, required this.subscriptionPlanId, required this.noOfSeats});

  final int subscriptionPlanId;
  final int noOfSeats;
  final int? invoiceId;

  List<Object> get props => [subscriptionPlanId, noOfSeats];
}

class CapturePaymentEvent extends PaymentEvent {
  CapturePaymentEvent({required this.data});

  final Map<String, dynamic> data;

  List<Object> get props => [data];
}

class GetTransactionsEvent extends PaymentEvent {}
