import 'dart:math';

import 'package:connect/config/constants.dart';
import 'package:connect/pages/home/home_page.dart';
import 'package:connect/reactive/blocs/authentication/authentication_bloc.dart';
import 'package:connect/reactive/blocs/subscription_plan/subscription_plan_bloc.dart';
import 'package:connect/utilities/db.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_acrylic/flutter_acrylic.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';

import 'app_router.dart';
import 'config/theme.dart';
import 'reactive/blocs/payment/payment_bloc.dart';
import 'reactive/providers/app_provider.dart';
import 'utilities/preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Preferences.instance;

  if (!kIsWeb) {
    await windowManager.ensureInitialized();
    await DB.initialize;
    if (_isDesktop) {
      // _setupAcrylic();
      final size = WidgetsBinding.instance.window.physicalSize;
      double ratio = WidgetsBinding.instance.window.devicePixelRatio;
      double width = size.width / ratio;
      WindowOptions windowOptions = WindowOptions(
          size: Size(max(width, 1200), size.height), backgroundColor: Colors.transparent, skipTaskbar: false, titleBarStyle: TitleBarStyle.hidden, center: true);
      windowManager.waitUntilReadyToShow(windowOptions, () async {
        await windowManager.show();
        await windowManager.focus();
      });
    }
  }

  runApp(const ConnectApp());
}

bool get _isDesktop {
  if (kIsWeb) return false;
  return [
    TargetPlatform.windows,
    TargetPlatform.linux,
    TargetPlatform.macOS,
  ].contains(defaultTargetPlatform);
}

Future<void> _setupAcrylic() async {
  await Window.initialize();
  Window.enterFullscreen();
  Window.showTitle();
}

class ConnectApp extends StatefulWidget {
  const ConnectApp({super.key});

  @override
  State<ConnectApp> createState() => _ConnectAppState();
}

class _ConnectAppState extends State<ConnectApp> with WindowListener {
  @override
  void initState() {
    windowManager.addListener(this);
    super.initState();
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthenticationBloc>(create: (context) => AuthenticationBloc()),
        BlocProvider<PaymentBloc>(create: (context) => PaymentBloc()),
        BlocProvider<SubscriptionPlanBloc>(create: (context) => SubscriptionPlanBloc()),
      ],
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (context) => AppProvider()),
        ],
        child: GetMaterialApp(
          title: '$kOrgName $kAppName',
          theme: kLightTheme,
          darkTheme: kDarkTheme,
          debugShowCheckedModeBanner: false,
          home: const HomePage(),
          onGenerateRoute: generateRoute,
          onUnknownRoute: generateRoute,
          // shortcuts: ,
        ),
      ),
    );
  }
}
