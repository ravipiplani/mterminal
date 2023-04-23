import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../layout/device.dart';
import '../../widgets/logo.dart';

class PaymentFailurePage extends StatefulWidget {
  const PaymentFailurePage({super.key});

  @override
  _PaymentFailurePageState createState() => _PaymentFailurePageState();
}

class _PaymentFailurePageState extends State<PaymentFailurePage> {
  @override
  Widget build(BuildContext context) {
    return _view();
  }

  Widget _view() => Scaffold(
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
                    'Payment failed. Please try again.',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ));
}
