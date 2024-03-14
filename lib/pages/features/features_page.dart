import 'package:flutter/material.dart';

import '../../layout/device.dart';

class FeaturesPage extends StatefulWidget {
  const FeaturesPage({super.key});

  @override
  State<FeaturesPage> createState() => _FeaturesPageState();
}

class _FeaturesPageState extends State<FeaturesPage> {
  final _features = {
    'SHORTCUTS': 'One-Click Script Execution on Remote Servers',
    'DRONE': 'Offers real-time monitoring of server performance and resource utilisation.',
    'THEME': 'Customise settings, themes, and configurations according to your preferences'
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
      margin: EdgeInsets.only(top: Device.dockMargin(context)),
      padding: Device.isDesktop(context) ? EdgeInsets.zero : EdgeInsets.all(Device.margin(context)),
      child: Device(
        child: ListView(
            children: _features.entries
                .map((e) => Card(
                        child: ListTile(
                      title: Text(e.key),
                      subtitle: Text(e.value),
                    )))
                .toList()),
      ),
    ));
  }
}
