import 'package:flutter/material.dart';

import '../layout/device.dart';

class PricingCard extends StatelessWidget {
  const PricingCard(
      {super.key,
      this.showPrice = true,
      required this.planName,
      required this.planCostDisplay,
      required this.helpText1,
      required this.helpText2,
      required this.buttonText,
      required this.description,
      required this.features,
      this.color,
      this.onPressed});

  final bool showPrice;
  final String planName;
  final String planCostDisplay;
  final String helpText1;
  final String helpText2;
  final String buttonText;
  final String description;
  final List<String> features;
  final Color? color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Device.margin(context) * 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            planName,
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: color),
          ),
          if (showPrice) ...[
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
            )
          ],
          SizedBox(height: Device.margin(context)),
          FilledButton(onPressed: onPressed, style: FilledButton.styleFrom(backgroundColor: color), child: Text(buttonText)),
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
    );
  }
}
