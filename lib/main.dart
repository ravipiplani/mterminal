import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_acrylic/flutter_acrylic.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:connect/config/constants.dart';
import 'package:connect/pages/home/home_page.dart';
import 'package:connect/utilities/db.dart';

import 'config/theme.dart';
import 'reactive/providers/app_provider.dart';
import 'utilities/preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Preferences.instance;
  await DB.initialize;

  if (_isDesktop) {
    _setupAcrylic();
  }

  runApp(const TerminalApp());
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
  await Window.makeTitlebarTransparent();
  await Window.setEffect(effect: WindowEffect.aero, color: Colors.white);
  await Window.setBlurViewState(MacOSBlurViewState.active);
}

class TerminalApp extends StatelessWidget {
  const TerminalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AppProvider()),
      ],
      child: GetMaterialApp(
        title: '$kOrgName $kAppName',
        theme: kLightTheme,
        darkTheme: kDarkTheme,
        debugShowCheckedModeBanner: false,
        home: const HomePage(),
        // shortcuts: ,
      ),
    );
  }
}
