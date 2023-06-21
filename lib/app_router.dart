import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import 'pages/auth/login_page.dart';
import 'pages/auth/signup_page.dart';
import 'pages/home/home_page.dart';
import 'pages/pricing/payment_failure_page.dart';
import 'pages/pricing/pricing_page.dart';
import 'reactive/providers/app_provider.dart';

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
      if (kIsWeb && Get.context != null && !_isLoggedIn) {
        return generateRoute(const RouteSettings(name: AppRouter.authLoginPageRoute));
      }
      return _getPageRoute(const HomePage(), settings);
    case AppRouter.pricingPageRoute:
      return _getPageRoute(const PricingPage(), settings);
    case AppRouter.paymentFailurePageRoute:
      return _getPageRoute(const PaymentFailurePage(), settings);
    case AppRouter.authLoginPageRoute:
      if (_isLoggedIn) {
        return generateRoute(const RouteSettings(name: AppRouter.homePageRoute));
      }
      return _getPageRoute(const LoginPage(), settings);
    case AppRouter.authSignupPageRoute:
      if (_isLoggedIn) {
        return generateRoute(const RouteSettings(name: AppRouter.homePageRoute));
      }
      return _getPageRoute(const SignupPage(), settings);
    default:
      return generateRoute(const RouteSettings(name: AppRouter.homePageRoute));
  }
}

bool get _isLoggedIn => Get.context != null && Provider.of<AppProvider>(Get.context!, listen: false).isLoggedIn;

PageRoute _getPageRoute(Widget child, RouteSettings settings) {
  return MaterialPageRoute(builder: (_) => SelectionArea(child: child), settings: RouteSettings(name: settings.name));
}
