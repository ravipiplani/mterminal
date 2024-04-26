import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../../app_router.dart';
import '../../config/keys.dart';
import '../../config/lottie_files.dart';
import '../../models/payment_order.dart';
import '../../reactive/blocs/payment/payment_bloc.dart';
import '../../services/user_service.dart';
import '../../utilities/get_mterminal.dart';
import '../../utilities/payment_gateway/payment_gateway.dart';

class PaymentInitiatePage extends StatefulWidget {
  const PaymentInitiatePage({super.key, required this.subscriptionPlanId, this.invoiceId, required this.noOfSeats});

  final int subscriptionPlanId;
  final int noOfSeats;
  final int? invoiceId;

  @override
  State<PaymentInitiatePage> createState() => _PaymentInitiatePageState();
}

class _PaymentInitiatePageState extends State<PaymentInitiatePage> {
  late int _gateway;
  late bool _isAppleDevice;

  @override
  void initState() {
    _isAppleDevice = Platform.isIOS || Platform.isMacOS;
    _gateway = _isAppleDevice ? 2 : 1;

    if (_isAppleDevice) {
      _initializeInAppPurchase();
    }

    BlocProvider.of<PaymentBloc>(context).add(
        CreatePaymentOrderEvent(gateway: _gateway, subscriptionPlanId: widget.subscriptionPlanId, invoiceId: widget.invoiceId, noOfSeats: widget.noOfSeats));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PaymentBloc, PaymentState>(listener: (context, state) async {
      if (state is CreatingPaymentOrderErrorState) {
        GetMterminal.snackBar(context, content: state.message);
        Get.back();
      }
      if (state is PaymentOrderCreatedState) {
        if (state.paymentOrder.gateway == Gateway.apple) {

        }
        else {
          final paymentGateway = PaymentGateway(
              context: context,
              type: PaymentGatewayType.razorpay,
              gatewayKey: state.paymentOrder.key,
              amount: state.paymentOrder.amount,
              currency: state.paymentOrder.currency,
              onSuccess: (orderId, paymentId, signature) {
                BlocProvider.of<PaymentBloc>(context)
                    .add(CapturePaymentEvent(data: {Keys.orderId: state.paymentOrder.orderId, Keys.paymentId: paymentId, Keys.signature: signature}));
              });
          paymentGateway.openGateway(token: state.paymentOrder.orderId);
        }
      }

      if (state is CapturingPaymentErrorState) {
        GetMterminal.snackBar(context, content: state.message);
      }
      if (state is PaymentCapturedState) {
        await UserService().me();
        Get.offAllNamed(AppRouter.paymentSuccessPageRoute);
      }
    }, builder: (context, state) {
      return Scaffold(body: Center(child: _body(state)));
    });
  }

  Widget _body(PaymentState state) {
    if (state is CapturingPaymentErrorState) {
      return Text(state.message);
    } else if (state is PaymentCapturedState) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [LottieBuilder.asset(LottieFiles.paymentSuccess, height: 200, repeat: false), const Text('Redirecting...')],
      );
    } else {
      return const CircularProgressIndicator();
    }
  }
}
