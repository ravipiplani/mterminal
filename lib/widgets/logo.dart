import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_router.dart';
import '../config/constants.dart';
import '../config/images.dart';

class Logo extends StatelessWidget {
  const Logo({super.key, this.link, this.onlyIcon = false});

  final String? link;
  final bool onlyIcon;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _onTap,
        child: onlyIcon
            ? Container(
                decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius:
                        const BorderRadius.all(Radius.circular(kCardRadius))),
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                child: const Image(
                  image: AssetImage(Images.icon),
                  height: 32,
                  color: Colors.white,
                ),
              )
            : const Image(
                image: AssetImage(Images.logo),
                height: 24,
              ),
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
