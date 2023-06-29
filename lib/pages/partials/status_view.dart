import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../../../layout/device.dart';
import '../../config/lottie_files.dart';

class StatusView extends StatelessWidget {
  const StatusView({super.key, required this.lottie, required this.title, this.buttonText, this.onPressed});

  final String lottie;
  final String title;
  final String? buttonText;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final btnText = buttonText ?? 'click here';
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Lottie.asset(LottieFiles.success, width: Device.grid(context) * 2),
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          SizedBox(height: Device.margin(context) * 2),
          if (onPressed != null) FilledButton(onPressed: onPressed, child: Text(btnText.toUpperCase()))
        ],
      ),
    );
  }
}
