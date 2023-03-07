import 'package:flutter/material.dart';

import 'pages/home/home_page.dart';
import 'pages/pricing/pricing_page.dart';

class AppRouter {
  AppRouter._();

  static const homePageRoute = '/';
  static const pricingPageRoute = '/pricing';
}

Route<dynamic> generateRoute(RouteSettings settings) {
  final uriData = Uri.parse(settings.name ?? '');
  switch (uriData.path) {
    case AppRouter.homePageRoute:
      return _getPageRoute(const HomePage(), settings);
    case AppRouter.pricingPageRoute:
      return _getPageRoute(const PricingPage(), settings);
    default:
      return generateRoute(const RouteSettings(name: AppRouter.homePageRoute));
  }
}

PageRoute _getPageRoute(Widget child, RouteSettings settings) {
  return MaterialPageRoute(builder: (_) => child, settings: RouteSettings(name: settings.name));
}
