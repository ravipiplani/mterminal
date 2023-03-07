import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../layout/device.dart';
import '../../reactive/providers/app_provider.dart';
import '../../widgets/logo.dart';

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
                    _pricingCard(
                        planName: 'Light',
                        planCostDisplay: 'Free',
                        helpText1: 'forever',
                        helpText2: 'for engineers',
                        buttonText: 'Active',
                        description: 'For engineers who need a reliable tool that covers all the needs and does not get in the way',
                        features: ['SSH', 'Single Device', '2 Active Connections:No of hosts you can connect to at the same time.', 'Port Forwarding']),
                    SizedBox(width: Device.column(context)),
                    _pricingCard(
                        color: Colors.green,
                        planName: 'Professional',
                        planCostDisplay: 'USD 4.9',
                        helpText1: 'per month',
                        helpText2: 'when paid annually',
                        buttonText: 'Confirm & Activate',
                        description: 'For professionals responsible for keeping the infrastructure up and running 24/7',
                        features: [
                          'All Light Features',
                          'Unlimited Devices',
                          'Unlimited Active Connections:No of hosts you can connect to at the same time.',
                          'Encrypted Vault',
                          'Early adopter professional support'
                        ])
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pricingCard(
      {required String planName,
      required String planCostDisplay,
      required String helpText1,
      required String helpText2,
      required String buttonText,
      required String description,
      required List<String> features,
      Color color = Colors.black}) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(Device.margin(context) * 2),
        child: Column(
          children: [
            Text(
              planName,
              style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: color),
            ),
            SizedBox(height: Device.margin(context) * 2),
            Text(
              planCostDisplay,
              style: Theme.of(context).textTheme.headlineMedium!.copyWith(color: Colors.black),
            ),
            SizedBox(height: Device.margin(context) * 2),
            Text(
              helpText1,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              helpText2,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            SizedBox(height: Device.margin(context)),
            FilledButton(onPressed: () {}, style: FilledButton.styleFrom(backgroundColor: color), child: Text(buttonText)),
            SizedBox(height: Device.margin(context) * 2),
            SizedBox(width: Device.column(context) * 2, child: Text(description)),
            SizedBox(height: Device.margin(context) * 2),
            ...features.map((e) {
              final values = e.split(':');
              return Container(
                margin: EdgeInsets.only(bottom: Device.margin(context)),
                child: FilterChip(
                  tooltip: values.length > 1 ? values[1] : null,
                  label: Text(values[0]),
                  selected: true,
                  onSelected: (v) {},
                ),
              );
            }).toList()
          ],
        ),
      ),
    );
  }
}
