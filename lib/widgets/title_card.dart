import 'package:flutter/material.dart';

import '../layout/device.dart';

class TitleCard extends StatelessWidget {
  const TitleCard({super.key, required this.child, required this.title});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(Device.margin(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: Device.margin(context)),
            child
          ],
        ),
      ),
    );
  }
}
