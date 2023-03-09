import 'package:connect/config/constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../layout/device.dart';
import '../../reactive/providers/app_provider.dart';
import '../../widgets/logo.dart';
import '../../widgets/pricing_card.dart';

class PricingPage extends StatefulWidget {
  const PricingPage({super.key});

  @override
  State<PricingPage> createState() => _PricingPageState();
}

class _PricingPageState extends State<PricingPage> {
  late AppProvider _watchAppProvider;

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
          : FloatingActionButton.extended(onPressed: () {}, label: const Text('Sign Up'), icon: const Icon(Icons.arrow_forward)),
      floatingActionButtonLocation: FloatingActionButtonLocation.endContained,
      bottomNavigationBar: BottomAppBar(
        child: Row(
          children: [
            IconButton(
              onPressed: () {
                Get.back();
              },
              icon: const Icon(Icons.home),
            )
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Device(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Logo(
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Container(
                  margin: EdgeInsets.symmetric(vertical: Device.margin(context) * 4),
                  child: Text(
                    'Try mConnect for free. No credit card required.',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
                Wrap(
                  direction: Device.isDesktop(context) ? Axis.horizontal : Axis.vertical,
                  children: [
                    const PricingCard(
                        planName: 'Light',
                        planCostDisplay: 'Free',
                        helpText1: 'forever',
                        helpText2: 'for engineers',
                        buttonText: 'Active',
                        description: 'For engineers who need a reliable tool that covers all the needs and does not get in the way',
                        features: kLightPlanFeatures),
                    SizedBox(width: Device.column(context)),
                    const PricingCard(
                        color: Colors.green,
                        planName: 'Professional',
                        planCostDisplay: 'USD 4.9',
                        helpText1: 'per month',
                        helpText2: 'when paid annually',
                        buttonText: 'Confirm & Activate',
                        description: 'For professionals responsible for keeping the infrastructure up and running 24/7',
                        features: kProfessionalPlanFeatures)
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
