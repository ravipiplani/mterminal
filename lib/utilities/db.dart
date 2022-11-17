import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

mixin DB {
  static Database? _database;

  static Database get instance => _database!;

  static Future<void> get initialize async {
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
              'CREATE TABLE hosts(id INTEGER NOT NULL PRIMARY KEY, name TEXT NOT NULL, address TEXT NOT NULL, port INTEGER NOT NULL, username TEXT NOT NULL, identity_id INTEGER NOT NULL REFERENCES identities(id))',
            );
            db.execute(
              'CREATE TABLE host_tag(host_id INTEGER NOT NULL REFERENCES hosts(id), tag_id INTEGER NOT NULL REFERENCES tags(id))',
            );
            db.insert(
              'tags',
              {"name": "dev"},
              conflictAlgorithm: ConflictAlgorithm.fail,
            );
            db.insert(
              'tags',
              {"name": "prod"},
              conflictAlgorithm: ConflictAlgorithm.fail,
            );
          },
          version: 1,
        ));
    _database = database;
  }
}
