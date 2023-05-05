import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_router.dart';
import '../config/colors.dart';

class Logo extends StatelessWidget {
  const Logo({super.key, this.isDense = false, this.link});

  final bool isDense;
  final String? link;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = isDense
        ? Theme.of(context).textTheme.titleLarge
        : Theme.of(context).textTheme.headlineMedium;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _onTap,
        child: RichText(
            text: TextSpan(text: 'm', style: effectiveStyle, children: [
          TextSpan(
              text: 'Connect',
              style: effectiveStyle!.copyWith(color: kPrimaryLight))
        ])),
      ),
    );
  }

  void _onTap() {
    if (link != null) {
      launchUrl(
        Uri.parse(link!),
        webOnlyWindowName: '_self',
      );
    } else {
      Get.offAllNamed(AppRouter.homePageRoute);
    }
  }
}
