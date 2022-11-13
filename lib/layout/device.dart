import 'package:flutter/material.dart';

import '../config/constants.dart';
import 'responsive_builder.dart';

class Device extends StatelessWidget {
  const Device({Key? key, this.mobile, this.screen, this.desktop, this.desktopMobileView, this.modalView = false}) : super(key: key);

  final Widget? mobile;
  final Widget? desktop;
  final Widget? screen;
  final bool? desktopMobileView;
  final bool? modalView;

  static const mobileWidth = 720;
  static const desktopWidth = 900;

  static bool narrow(BuildContext context) => width(context) < mobileWidth;

  static double width(BuildContext context) => MediaQuery.of(context).size.shortestSide;

  static double height(BuildContext context) => MediaQuery.of(context).size.height;

  static double actualWidth(BuildContext context) => MediaQuery.of(context).size.width;

  static int layout(BuildContext context) => narrow(context) ? kMobileColumns : kDesktopColumns;

  static double margin(BuildContext context) => grid(context) * kRatioMargin;

  static double column(BuildContext context) => grid(context) * kRatioContent;

  static double grid(BuildContext context) => width(context) / layout(context);

  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 650;
  }

  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.width >= 650 && MediaQuery.of(context).size.width < 1100;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1100;
  }

  static bool isDesktop1200(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1200;
  }

  static bool isDesktop1440(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1440;
  }

  static bool isTabletDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 650;
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, size, widget) {
        Widget? widget;
        final width = MediaQuery.of(context).size.width;
        if (width > desktopWidth) {
          widget = screen ?? (desktopMobileView == true ? _constrainWidth(context, width: kDesktopConstrainedWidth) : Center(child: desktop));
        } else if (width > mobileWidth) {
          widget = desktopMobileView == true ? _constrainWidth(context, width: kDesktopConstrainedWidth) : mobile;
        } else {
          widget = mobile ?? desktop;
        }
        return widget ?? Container();
      },
    );
  }

  Widget _constrainWidth(BuildContext context, {required double width}) {
    if (modalView == true) {
      return desktop ?? const SizedBox();
    } else {
      return Align(
        alignment: Alignment.topCenter,
        child: Container(
          constraints: BoxConstraints(maxWidth: width, minHeight: height(context) - kToolbarHeight),
          decoration: BoxDecoration(boxShadow: [BoxShadow(color: Colors.grey.shade50, blurRadius: 10, spreadRadius: 2)], color: Colors.white),
          child: desktop,
        ),
      );
    }
  }
}
