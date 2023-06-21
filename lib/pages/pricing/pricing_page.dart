import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app_router.dart';
import '../../config/endpoint.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../models/license.dart';
import '../../reactive/blocs/subscription_plan/subscription_plan_bloc.dart';
import '../../reactive/providers/app_provider.dart';
import '../../utilities/get_mterminal.dart';
import '../../utilities/helper.dart';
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
    BlocProvider.of<SubscriptionPlanBloc>(context).add(GetSubscriptionPlansEvent());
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
                  margin: EdgeInsets.symmetric(vertical: Device.margin(context) * 4),
                  child: Text(
                    'Try mTerminal for free. No credit card required.',
                    style: Device.isDesktop(context) ? Theme.of(context).textTheme.displaySmall : Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                ),
                BlocBuilder<SubscriptionPlanBloc, SubscriptionPlanState>(builder: (context, state) {
                  if (state is RetrievingSubscriptionPlansState) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is SubscriptionPlansRetrievedState) {
                    return Wrap(
                        crossAxisAlignment: Device.isDesktop(context) ? WrapCrossAlignment.start : WrapCrossAlignment.center,
                        direction: Device.isDesktop(context) ? Axis.horizontal : Axis.vertical,
                        children: state.subscriptionPlans.map((subscriptionPlan) {
                          final isSubscriptionPlanActive = _activeLicense != null && _activeLicense!.subscriptionPlan.id == subscriptionPlan.id;
                          return Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: Device.isDesktop(context) ? Device.margin(context) : 0,
                                vertical: Device.isDesktop(context) ? 0 : Device.margin(context)),
                            child: PricingCard(
                                color: subscriptionPlan.costPerMonth != 0.0 ? Colors.green : null,
                                planName: subscriptionPlan.name,
                                planCostDisplay: subscriptionPlan.planCostDisplay,
                                helpText1: subscriptionPlan.helpText1,
                                helpText2: subscriptionPlan.helpText2,
                                buttonText: isSubscriptionPlanActive ? 'Active' : 'Choose & Activate',
                                onPressed: isSubscriptionPlanActive
                                    ? null
                                    : () {
                                        if (subscriptionPlan.costPerMonth > 0.0) {
                                          if (kIsWeb) {
                                            Get.toNamed(AppRouter.paymentInitiatePageRoute, parameters: {
                                              Keys.subscriptionPlanId: subscriptionPlan.id.toString(),
                                            });
                                          }
                                          else {
                                            Helper.openUrl(url: 'https://google.com');
                                            // Helper.openUrl(url: '${Endpoint.app}/${AppRouter.paymentInitiatePageRoute}');
                                          }
                                        }
                                      },
                                description: subscriptionPlan.description,
                                features: subscriptionPlan.features),
                          );
                        }).toList());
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
