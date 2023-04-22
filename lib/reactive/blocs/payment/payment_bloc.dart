import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../models/payment_order.dart';
import '../../../services/payment_service.dart';

part 'payment_event.dart';
part 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentBloc() : super(UninitializedState()) {
    on<CreatePaymentOrderEvent>(_onInitiatePaymentEvent);
    on<VerifyPaymentEvent>(_onVerifyPaymentEvent);
  }

  final _paymentService = PaymentService();

  PaymentState get initialState => UninitializedState();

  Future<void> _onInitiatePaymentEvent(CreatePaymentOrderEvent event, Emitter<PaymentState> emit) async {
    emit(CreatingPaymentOrderState());
    try {
      final paymentOrder = await _paymentService.createOrder(subscriptionPlanId: event.subscriptionPlanId);
      emit(PaymentOrderCreatedState(paymentOrder: paymentOrder));
    } on Exception catch (e) {
      emit(CreatingPaymentOrderErrorState(message: e.toString()));
    }
  }

  Future<void> _onVerifyPaymentEvent(VerifyPaymentEvent event, Emitter<PaymentState> emit) async {
    emit(VerifyingPaymentState());
    try {
      // final response = await _paymentService.verifyPayment(data: event.data);
      // emit(PaymentVerifiedState(transactionDetailId: response));
    } on Exception catch (e) {
      emit(VerifyingPaymentErrorState(message: e.toString()));
    }
  }
}
