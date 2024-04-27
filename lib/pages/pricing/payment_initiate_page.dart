import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_wrappers.dart';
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
  late bool _isAppleDevice;
  late InAppPurchase _inAppPurchase;
  late StreamSubscription<List<PurchaseDetails>> _subscription;
  late bool _isAppStoreAvailable;
  late List<String> _kProductIds;
  List<ProductDetails> _products = [];
  late PaymentOrder _paymentOrder;

  final String yearlyPlan = 'PRO';

  @override
  void initState() {
    _isAppleDevice = Platform.isIOS || Platform.isMacOS;
    _gateway = _isAppleDevice ? 2 : 1;
    _kProductIds = <String>[yearlyPlan];

    if (_isAppleDevice) {
      _initializeInAppPurchase();
    }

    BlocProvider.of<PaymentBloc>(context).add(
        CreatePaymentOrderEvent(gateway: _gateway, subscriptionPlanId: widget.subscriptionPlanId, invoiceId: widget.invoiceId, noOfSeats: widget.noOfSeats));
    super.initState();
  }

  @override
  void dispose() {
    if (Platform.isIOS) {
      var iosPlatformAddition = _inAppPurchase.getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>();
      iosPlatformAddition.setDelegate(null);
    }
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
        _paymentOrder = state.paymentOrder;
        if (state.paymentOrder.gateway == Gateway.apple) {
          final purchaseParam = PurchaseParam(
            productDetails: _products.firstWhere((element) => element.id == widget.appleLineItemID),
            applicationUserName: null,
          );
          _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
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

  void _initializeInAppPurchase() {
    _inAppPurchase = InAppPurchase.instance;
    final Stream<List<PurchaseDetails>> purchaseStream = _inAppPurchase.purchaseStream;
    _subscription = purchaseStream.listen((purchaseDetails) {
      _listenToPurchaseStream(purchaseDetails);
    }, onDone: () {
      _subscription.cancel();
    }, onError: (error) {
      _subscription.resume();
    });
    _initStoreInfo();
  }

  Future<void> _initStoreInfo() async {
    _isAppStoreAvailable = await _inAppPurchase.isAvailable();
    if (!_isAppStoreAvailable) {
      return;
    }

    if (Platform.isIOS) {
      var iosPlatformAddition = _inAppPurchase.getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>();
      await iosPlatformAddition.setDelegate(ExamplePaymentQueueDelegate());
    }

    ProductDetailsResponse productDetailResponse = await _inAppPurchase.queryProductDetails(_kProductIds.toSet());
    if (productDetailResponse.error != null) {
      return;
    }

    if (productDetailResponse.productDetails.isEmpty) {
      return;
    }

    _products = productDetailResponse.productDetails;
  }

  Future<void> _listenToPurchaseStream(List<PurchaseDetails> purchaseDetails) async {
    for (final purchaseDetail in purchaseDetails) {
      if (purchaseDetail.status == PurchaseStatus.pending) {
        // showPendingUI();
      } else {
        if (purchaseDetail.status == PurchaseStatus.error) {
          GetMterminal.snackBar(context, content: purchaseDetail.error?.message ?? 'Payment failed.');
          Get.offAllNamed(AppRouter.paymentFailurePageRoute);
        } else if (purchaseDetail.status == PurchaseStatus.purchased || purchaseDetail.status == PurchaseStatus.restored) {
          BlocProvider.of<PaymentBloc>(context).add(CapturePaymentEvent(
              transactionId: _paymentOrder.id,
              data: {Keys.paymentId: purchaseDetail.purchaseID, Keys.signature: purchaseDetail.verificationData.serverVerificationData}));
          // bool valid = await _verifyPurchase(purchaseDetail);
          // if (valid) {
          //   deliverProduct(purchaseDetail);
          // } else {
          //   _handleInvalidPurchase(purchaseDetail);
          //   return;
          // }
        }
        if (purchaseDetail.pendingCompletePurchase) {
          await _inAppPurchase.completePurchase(purchaseDetail);
        }
      }
    }
  }
}

/// Example implementation of the
/// [`SKPaymentQueueDelegate`](https://developer.apple.com/documentation/storekit/skpaymentqueuedelegate?language=objc).
///
/// The payment queue delegate can be implementated to provide information
/// needed to complete transactions.
class ExamplePaymentQueueDelegate implements SKPaymentQueueDelegateWrapper {
  @override
  bool shouldContinueTransaction(SKPaymentTransactionWrapper transaction, SKStorefrontWrapper storefront) {
    return true;
  }

  @override
  bool shouldShowPriceConsent() {
    return false;
  }
}
