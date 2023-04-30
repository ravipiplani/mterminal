import 'package:flutter/material.dart';

import 'pages/auth/login_page.dart';
import 'pages/auth/signup_page.dart';
import 'pages/home/home_page.dart';
import 'pages/pricing/payment_failure_page.dart';
import 'pages/pricing/pricing_page.dart';

class AppRouter {
  AppRouter._();

  static const homePageRoute = '/';
  static const pricingPageRoute = '/pricing';
  static const paymentFailurePageRoute = '/payment/failure';
  static const authLoginPageRoute = '/auth/login';
  static const authSignupPageRoute = '/auth/signup';
}

Route<dynamic> generateRoute(RouteSettings settings) {
  final uriData = Uri.parse(settings.name ?? '');
  switch (uriData.path) {
    case AppRouter.homePageRoute:
      return _getPageRoute(const HomePage(), settings);
    case AppRouter.pricingPageRoute:
      return _getPageRoute(const PricingPage(), settings);
    case AppRouter.paymentFailurePageRoute:
      return _getPageRoute(const PaymentFailurePage(), settings);
    case AppRouter.authLoginPageRoute:
      return _getPageRoute(const LoginPage(), settings);
    case AppRouter.authSignupPageRoute:
      return _getPageRoute(const SignupPage(), settings);
    default:
      return generateRoute(const RouteSettings(name: AppRouter.homePageRoute));
  }
}

PageRoute _getPageRoute(Widget child, RouteSettings settings) {
  return MaterialPageRoute(builder: (_) => child, settings: RouteSettings(name: settings.name));
}
