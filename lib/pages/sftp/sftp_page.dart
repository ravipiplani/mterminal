import 'package:flutter/material.dart';

import '../../config/images.dart';
import '../../layout/device.dart';

class SFTPPage extends StatefulWidget {
  const SFTPPage({super.key});

  @override
  State<SFTPPage> createState() => _SFTPPageState();
}

class _SFTPPageState extends State<SFTPPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image(image: const AssetImage(Images.preferences), width: Device.grid(context) * 2),
          Text('SFTP', style: Theme.of(context).textTheme.displaySmall),
          Text('Coming Soon', style: Theme.of(context).textTheme.titleLarge)
        ],
      )),
    );
  }
}
