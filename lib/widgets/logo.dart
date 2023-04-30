import 'package:flutter/material.dart';

import '../config/colors.dart';

class Logo extends StatelessWidget {
  const Logo({super.key, this.isDense = false});

  final bool isDense;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = isDense ? Theme.of(context).textTheme.titleLarge : Theme.of(context).textTheme.headlineMedium;
    return RichText(
        text: TextSpan(text: 'm', style: effectiveStyle, children: [TextSpan(text: 'Connect', style: effectiveStyle!.copyWith(color: kPrimaryLight))]));
  }
}
