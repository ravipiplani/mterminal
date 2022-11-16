import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_acrylic/flutter_acrylic.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:terminal/config/constants.dart';
import 'package:terminal/models/tag.dart';
import 'package:terminal/pages/home/home_page.dart';
import 'package:terminal/services/tag_service.dart';

import 'config/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  _setupDatabase();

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

Future<void> _setupDatabase() async {
  sqfliteFfiInit();
  var databaseFactory = databaseFactoryFfi;
  final database = await databaseFactory.openDatabase(join(await getDatabasesPath(), 'melon_connect.db'),
      options: OpenDatabaseOptions(
        onCreate: (db, version) {
          // Run the CREATE TABLE statement on the database.
          db.execute(
            'CREATE TABLE identities(id INTEGER NOT NULL PRIMARY KEY, name TEXT NOT NULL UNIQUE, type TEXT NOT NULL, password TEXT, pem_key TEXT)',
          );
          db.execute(
            'CREATE TABLE tags(id INTEGER NOT NULL PRIMARY KEY, name TEXT NOT NULL UNIQUE)',
          );
          db.execute(
            'CREATE TABLE hosts(id INTEGER NOT NULL PRIMARY KEY, name TEXT NOT NULL, endpoint TEXT NOT NULL, port INTEGER NOT NULL, username TEXT NOT NULL, identity_id INTEGER NOT NULL REFERENCES identities(id))',
          );
          db.execute(
            'CREATE TABLE host_tag(id INTEGER NOT NULL PRIMARY KEY, host_id INTEGER NOT NULL REFERENCES hosts(id), tag_id INTEGER NOT NULL REFERENCES tags(id))',
          );
        },
        version: 1,
      ));
  final tag = Tag(id: 0, name: 'prod');
  TagService().insertTag(tag);
}

class TerminalApp extends StatelessWidget {
  const TerminalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kAppTitle,
      theme: kLightTheme,
      darkTheme: kDarkTheme,
      debugShowCheckedModeBanner: false,
      home: const HomePage(),
      // shortcuts: ,
    );
  }
}
