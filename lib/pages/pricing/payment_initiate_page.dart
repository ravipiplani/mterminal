import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:lottie/lottie.dart';

import '../../app_router.dart';
import '../../config/keys.dart';
import '../../config/lottie_files.dart';
import '../../models/payment_order.dart';
import '../../reactive/blocs/payment/payment_bloc.dart';
import '../../services/user_service.dart';
import '../../utilities/app_store.dart';
import '../../utilities/get_mterminal.dart';
import '../../utilities/payment_gateway/payment_gateway.dart';
import '../../widgets/gradient_container.dart';
import '../partials/status_view.dart';

class PaymentInitiatePage extends StatefulWidget {
  const PaymentInitiatePage({super.key, required this.subscriptionPlanId, this.invoiceId, required this.noOfSeats, this.appleLineItemID});

  final int subscriptionPlanId;
  final String? appleLineItemID;
  final int noOfSeats;
  final int? invoiceId;

  @override
  State<PaymentInitiatePage> createState() => _PaymentInitiatePageState();
}

class _PaymentInitiatePageState extends State<PaymentInitiatePage> {
  late int _gateway;
  late StreamSubscription<List<PurchaseDetails>> _subscription;
  late PaymentOrder _paymentOrder;
  late PurchaseDetails _purchaseDetail;

  final String yearlyPlan = 'PRO';

  @override
  void initState() {
    _gateway = AppStore.isAppleDevice ? 2 : 1;

    if (AppStore.isAppleDevice) {
      _initializeInAppPurchase();
    }

    BlocProvider.of<PaymentBloc>(context).add(
        CreatePaymentOrderEvent(gateway: _gateway, subscriptionPlanId: widget.subscriptionPlanId, invoiceId: widget.invoiceId, noOfSeats: widget.noOfSeats));
    super.initState();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PaymentBloc, PaymentState>(listener: (context, state) async {
      if (state is CreatingPaymentOrderErrorState) {
        GetMterminal.snackBar(context, content: state.message);
        Get.back();
      }
      if (state is PaymentOrderCreatedState) {
        await Future.delayed(const Duration(seconds: 2));
        _paymentOrder = state.paymentOrder;
        if (state.paymentOrder.gateway == Gateway.apple) {
          final purchaseParam = AppStorePurchaseParam(
              productDetails: AppStore.products.firstWhere((element) => element.id == widget.appleLineItemID),
              applicationUserName: GetMterminal.user().uuid,
              quantity: widget.noOfSeats,
              simulatesAskToBuyInSandbox: true);
          AppStore.inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
        } else {
          final paymentGateway = PaymentGateway(
              context: context,
              type: PaymentGatewayType.razorpay,
              gatewayKey: state.paymentOrder.key,
              amount: state.paymentOrder.amount,
              currency: state.paymentOrder.currency,
              onSuccess: (orderId, paymentId, signature) {
                BlocProvider.of<PaymentBloc>(context)
                    .add(CapturePaymentEvent(transactionId: _paymentOrder.id, data: {Keys.paymentId: paymentId, Keys.signature: signature}));
              });
          paymentGateway.openGateway(token: state.paymentOrder.orderId!);
        }
      }

      if (state is CapturingPaymentErrorState) {
        GetMterminal.snackBar(context, content: state.message);
      }
      if (state is PaymentCapturedState) {
        await UserService().me();
        if (AppStore.isAppleDevice && _purchaseDetail.pendingCompletePurchase) {
          await AppStore.inAppPurchase.completePurchase(_purchaseDetail);
        }
        Get.offAllNamed(AppRouter.paymentSuccessPageRoute);
      }
    }, builder: (context, state) {
      return Scaffold(body: GradientContainer(child: Center(child: _body(state))));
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
      return const StatusView(
        lottie: LottieFiles.loader,
        title: 'Payment in progress..',
      );
    }
  }

  void _initializeInAppPurchase() {
    final Stream<List<PurchaseDetails>> purchaseStream = AppStore.inAppPurchase.purchaseStream;
    _subscription = purchaseStream.listen((purchaseDetails) {
      _listenToPurchaseStream(purchaseDetails);
    }, onDone: () {
      _subscription.cancel();
    }, onError: (error) {
      _subscription.resume();
    });
    AppStore.inAppPurchase.restorePurchases(applicationUserName: GetMterminal.user().uuid);
  }

  Future<void> _listenToPurchaseStream(List<PurchaseDetails> purchaseDetails) async {
    print('purchaseDetails $purchaseDetails');
    for (final purchaseDetail in purchaseDetails) {
      if (purchaseDetail.status == PurchaseStatus.pending) {
        // showPendingUI();
      } else {
        if (purchaseDetail.status == PurchaseStatus.error || purchaseDetail.status == PurchaseStatus.canceled) {
          GetMterminal.snackBar(context, content: 'Payment failed.');
          Get.offAllNamed(AppRouter.paymentFailurePageRoute);
        } else if (purchaseDetail.status == PurchaseStatus.purchased || purchaseDetail.status == PurchaseStatus.restored) {
          _purchaseDetail = purchaseDetail;
          BlocProvider.of<PaymentBloc>(context).add(CapturePaymentEvent(
              transactionId: _paymentOrder.id,
              data: {Keys.paymentId: purchaseDetail.purchaseID, Keys.signature: purchaseDetail.verificationData.serverVerificationData}));
        }
      }
    }
  }
}
