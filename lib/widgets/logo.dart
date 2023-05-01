import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app_router.dart';
import '../config/colors.dart';

class Logo extends StatelessWidget {
  const Logo({super.key, this.isDense = false});

  final bool isDense;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = isDense ? Theme.of(context).textTheme.titleLarge : Theme.of(context).textTheme.headlineMedium;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _goToHome,
        child: RichText(
            text: TextSpan(text: 'm', style: effectiveStyle, children: [TextSpan(text: 'Connect', style: effectiveStyle!.copyWith(color: kPrimaryLight))])),
      ),
    );
  }

  void _goToHome() {
    Get.offAllNamed(AppRouter.homePageRoute);
  }
}
