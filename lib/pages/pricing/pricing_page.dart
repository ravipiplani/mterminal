import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app_router.dart';
import '../../config/endpoint.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../models/license.dart';
import '../../reactive/blocs/payment/payment_bloc.dart';
import '../../reactive/blocs/subscription_plan/subscription_plan_bloc.dart';
import '../../reactive/providers/app_provider.dart';
import '../../services/authentication_service.dart';
import '../../utilities/get_mterminal.dart';
import '../../utilities/payment_gateway/payment_gateway.dart';
import '../../widgets/logo.dart';
import '../../widgets/pricing_card.dart';

class PricingPage extends StatefulWidget {
  const PricingPage({super.key});

  @override
  State<PricingPage> createState() => _PricingPageState();
}

class _PricingPageState extends State<PricingPage> {
  late AppProvider _watchAppProvider;
  License? _activeLicense;

  @override
  void initState() {
    BlocProvider.of<SubscriptionPlanBloc>(context)
        .add(GetSubscriptionPlansEvent());
    try {
      _activeLicense = GetMterminal.user().teams.first.activeLicense;
    } on Exception {
      _activeLicense = null;
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _watchAppProvider = context.watch<AppProvider>();
    return Scaffold(
      floatingActionButton: _watchAppProvider.isLoggedIn
          ? FloatingActionButton.extended(
              onPressed: () {
                Get.back();
              },
              label: const Text('My Account'),
              icon: const Icon(Icons.verified_user))
          : FloatingActionButton.extended(
              onPressed: () {
                Get.toNamed(AppRouter.authSignupPageRoute);
              },
              label: const Text('Sign Up'),
              icon: const Icon(Icons.arrow_forward)),
      floatingActionButtonLocation: FloatingActionButtonLocation.endContained,
      bottomNavigationBar: BottomAppBar(
        child: Row(
          children: [
            IconButton(
              onPressed: () {
                launchUrl(
                  Uri.parse(Endpoint.website),
                  webOnlyWindowName: '_self',
                );
              },
              icon: const Icon(Icons.home),
            )
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(Device.margin(context)),
          child: Device(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Logo(),
                Container(
                  margin: EdgeInsets.symmetric(
                      vertical: Device.margin(context) * 4),
                  child: Text(
                    'Try mTerminal for free. No credit card required.',
                    style: Device.isDesktop(context)
                        ? Theme.of(context).textTheme.displaySmall
                        : Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                ),
                BlocBuilder<SubscriptionPlanBloc, SubscriptionPlanState>(
                    builder: (context, state) {
                  if (state is RetrievingSubscriptionPlansState) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is SubscriptionPlansRetrievedState) {
                    return BlocConsumer<PaymentBloc, PaymentState>(
                        listener: (context, paymentState) async {
                      if (paymentState is CreatingPaymentOrderErrorState) {
                        Get.snackbar('Error', paymentState.message,
                            snackPosition: SnackPosition.BOTTOM);
                      }
                      if (paymentState is PaymentOrderCreatedState) {
                        final paymentGateway = PaymentGateway(
                            context: context,
                            type: PaymentGatewayType.razorpay,
                            gatewayKey: paymentState.paymentOrder.key,
                            amount: paymentState.paymentOrder.amount,
                            onSuccess: (orderId, paymentId, signature) {
                              BlocProvider.of<PaymentBloc>(context).add(
                                  CapturePaymentEvent(data: {
                                Keys.orderId: orderId,
                                Keys.paymentId: paymentId,
                                Keys.signature: signature
                              }));
                            });
                        paymentGateway.openGateway(
                            token: paymentState.paymentOrder.orderId);
                      }

                      if (paymentState is CapturingPaymentErrorState) {
                        Get.snackbar('Error', paymentState.message,
                            snackPosition: SnackPosition.BOTTOM);
                      }
                      if (paymentState is PaymentCapturedState) {
                        await AuthenticationService().me();
                        Get.offAllNamed(AppRouter.homePageRoute);
                        Get.snackbar('Plan activated successfully.', '',
                            snackPosition: SnackPosition.BOTTOM);
                      }
                    }, builder: (context, paymentState) {
                      return Wrap(
                          crossAxisAlignment: Device.isDesktop(context)
                              ? WrapCrossAlignment.start
                              : WrapCrossAlignment.center,
                          direction: Device.isDesktop(context)
                              ? Axis.horizontal
                              : Axis.vertical,
                          children:
                              state.subscriptionPlans.map((subscriptionPlan) {
                            final isSubscriptionPlanActive =
                                _activeLicense != null &&
                                    _activeLicense!.subscriptionPlan.id ==
                                        subscriptionPlan.id;
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: Device.isDesktop(context)
                                      ? Device.margin(context)
                                      : 0,
                                  vertical: Device.isDesktop(context)
                                      ? 0
                                      : Device.margin(context)),
                              child: PricingCard(
                                  color: subscriptionPlan.costPerMonth != 0.0
                                      ? Colors.green
                                      : null,
                                  planName: subscriptionPlan.name,
                                  planCostDisplay:
                                      subscriptionPlan.planCostDisplay,
                                  helpText1: subscriptionPlan.helpText1,
                                  helpText2: subscriptionPlan.helpText2,
                                  buttonText: isSubscriptionPlanActive
                                      ? 'Active'
                                      : paymentState
                                                  is CreatingPaymentOrderState ||
                                              paymentState
                                                  is CapturingPaymentState
                                          ? 'Activating...'
                                          : 'Choose & Activate',
                                  onPressed: isSubscriptionPlanActive ||
                                          paymentState
                                              is CreatingPaymentOrderState ||
                                          paymentState is CapturingPaymentState
                                      ? null
                                      : () {
                                          if (subscriptionPlan.costPerMonth >
                                              0.0) {
                                            BlocProvider.of<PaymentBloc>(
                                                    context)
                                                .add(CreatePaymentOrderEvent(
                                                    subscriptionPlanId:
                                                        subscriptionPlan.id));
                                          }
                                        },
                                  description: subscriptionPlan.description,
                                  features: subscriptionPlan.features),
                            );
                          }).toList());
                    });
                  } else if (state is RetrievingSubscriptionPlansErrorState) {
                    return ErrorWidget(Exception(state.message));
                  }
                  return Container();
                })
              ],
            ),
          ),
        ),
      ),
    );
  }
}
