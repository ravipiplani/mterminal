import 'package:flutter/material.dart';

import '../config/colors.dart';

class Logo extends StatelessWidget {
  const Logo({super.key, this.style});

  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = style ?? Theme.of(context).textTheme.titleLarge;
    return RichText(
        text: TextSpan(
            text: 'm',
            style: effectiveStyle,
            children: [TextSpan(text: 'Connect', style: effectiveStyle!.copyWith(color: kPrimaryLight))]));
  }
}
