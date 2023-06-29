import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import 'config/keys.dart';
import 'pages/auth/auto_login_page.dart';
import 'pages/auth/login_page.dart';
import 'pages/auth/signup_page.dart';
import 'pages/auth/signup_success_page.dart';
import 'pages/home/home_page.dart';
import 'pages/pricing/payment_failure_page.dart';
import 'pages/pricing/payment_initiate_page.dart';
import 'pages/pricing/payment_success_page.dart';
import 'pages/pricing/pricing_page.dart';
import 'reactive/providers/app_provider.dart';

class AppRouter {
  AppRouter._();

  static const homePageRoute = '/';
  static const pricingPageRoute = '/pricing';
  static const paymentInitiatePageRoute = '/payment/initiate';
  static const paymentSuccessPageRoute = '/payment/success';
  static const paymentFailurePageRoute = '/payment/failure';
  static const authLoginPageRoute = '/auth/login';
  static const authAutoLoginPageRoute = '/auth/auto_login';
  static const authSignupPageRoute = '/auth/signup';
  static const authSignupSuccessPageRoute = '/auth/signup/success';

  static const unprotectedRoutes = [authLoginPageRoute, authSignupPageRoute, authSignupSuccessPageRoute];
}

Route<dynamic> generateRoute(RouteSettings settings) {
  final uriData = Uri.parse(settings.name ?? '');

  // Redirect to home for unprotected routes
  if (AppRouter.unprotectedRoutes.contains(uriData.path) && _isLoggedIn) {
    return generateRoute(const RouteSettings(name: AppRouter.homePageRoute));
  }

  final queryParams = uriData.queryParameters;

  switch (uriData.path) {
    case AppRouter.homePageRoute:
      if (kIsWeb && Get.context != null && !_isLoggedIn) {
        return generateRoute(const RouteSettings(name: AppRouter.authLoginPageRoute));
      }
      return _getPageRoute(const HomePage(), settings);
    case AppRouter.pricingPageRoute:
      return _getPageRoute(const PricingPage(), settings);
    case AppRouter.paymentInitiatePageRoute:
      final subscriptionPlanId = queryParams.containsKey(Keys.subscriptionPlanId) ? queryParams[Keys.subscriptionPlanId] : null;
      final invoiceId = queryParams.containsKey(Keys.invoiceId) ? queryParams[Keys.invoiceId] : null;
      if (subscriptionPlanId == null) {
        return generateRoute(const RouteSettings(name: AppRouter.homePageRoute));
      }
      return _getPageRoute(PaymentInitiatePage(subscriptionPlanId: int.parse(subscriptionPlanId), invoiceId: int.tryParse(invoiceId ?? '')), settings);
    case AppRouter.paymentSuccessPageRoute:
      return _getPageRoute(const PaymentSuccessPage(), settings);
    case AppRouter.paymentFailurePageRoute:
      return _getPageRoute(const PaymentFailurePage(), settings);
    case AppRouter.authLoginPageRoute:
      return _getPageRoute(const LoginPage(), settings);
    case AppRouter.authAutoLoginPageRoute:
      final refresh = queryParams.containsKey(Keys.refresh) ? queryParams[Keys.refresh] : null;
      final redirectTo = queryParams.containsKey(Keys.redirectTo) ? queryParams[Keys.redirectTo] : null;
      if (refresh == null || redirectTo == null) {
        return generateRoute(const RouteSettings(name: AppRouter.homePageRoute));
      }
      return _getPageRoute(AutoLoginPage(refresh: refresh, redirectTo: redirectTo), settings);
    case AppRouter.authSignupPageRoute:
      return _getPageRoute(const SignupPage(), settings);
    case AppRouter.authSignupSuccessPageRoute:
      return _getPageRoute(const SignupSuccessPage(), settings);
    default:
      return generateRoute(const RouteSettings(name: AppRouter.homePageRoute));
  }
}

bool get _isLoggedIn => Get.context != null && Provider.of<AppProvider>(Get.context!, listen: false).isLoggedIn;

PageRoute _getPageRoute(Widget child, RouteSettings settings) {
  return MaterialPageRoute(builder: (_) => SelectionArea(child: child), settings: RouteSettings(name: settings.name));
}
