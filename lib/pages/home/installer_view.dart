import 'package:flutter/material.dart';

import '../../layout/device.dart';

class InstallerView extends StatelessWidget {
  const InstallerView({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Device(
        desktopMobileView: true,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Download App to super charge your development.', style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: Device.margin(context)),
            child,
          ],
        ),
      ),
    );
  }
}
