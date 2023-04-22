part of 'payment_bloc.dart';

abstract class PaymentState {
  PaymentState();
}

class UninitializedState extends PaymentState {}

//Initiate Payment
class CreatingPaymentOrderState extends PaymentState {}

class PaymentOrderCreatedState extends PaymentState {
  PaymentOrderCreatedState({required this.paymentOrder});

  final PaymentOrder paymentOrder;

  List<Object> get props => [paymentOrder];
}

class CreatingPaymentOrderErrorState extends PaymentState {
  CreatingPaymentOrderErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}

//Verify Payment
class VerifyingPaymentState extends PaymentState {}

class PaymentVerifiedState extends PaymentState {
  PaymentVerifiedState({required this.transactionDetailId});

  final int transactionDetailId;

  List<Object> get props => [transactionDetailId];
}

class VerifyingPaymentErrorState extends PaymentState {
  VerifyingPaymentErrorState({required this.message});

  final String message;

  List<Object> get props => [message];
}
