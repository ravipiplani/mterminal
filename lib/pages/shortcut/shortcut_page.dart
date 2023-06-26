import 'package:flutter/material.dart';

import '../../config/images.dart';
import '../../layout/device.dart';

class ShortcutPage extends StatefulWidget {
  const ShortcutPage({super.key});

  @override
  State<ShortcutPage> createState() => _ShortcutPageState();
}

class _ShortcutPageState extends State<ShortcutPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image(image: const AssetImage(Images.preferences), width: Device.grid(context) * 2),
          Text('Shortcuts', style: Theme.of(context).textTheme.displaySmall),
          Text('Coming Soon', style: Theme.of(context).textTheme.titleLarge)
        ],
      )),
    );
  }
}
