import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:connect/config/constants.dart';
import 'package:connect/utilities/helper.dart';

mixin DB {
  // https://github.com/tekartik/sqflite/blob/master/sqflite_common_ffi/doc/encryption_support.md
  static Database? _database;

  static Database get instance => _database!;

  static Future<void> get initialize async {
    var databaseFactory = databaseFactoryFfi;
    final databasePath = await Helper.getDatabasePath();
    final database = await databaseFactory.openDatabase(databasePath,
        options: OpenDatabaseOptions(
          onCreate: (db, version) {
            // Run the CREATE TABLE statement on the database.
            db.execute(
              'CREATE TABLE credentials(id INTEGER NOT NULL PRIMARY KEY, name TEXT NOT NULL UNIQUE, type INTEGER NOT NULL, password TEXT, private_key TEXT, deleted_on DATETIME)',
            );
            db.execute(
              'CREATE TABLE tags(id INTEGER NOT NULL PRIMARY KEY, name TEXT NOT NULL UNIQUE, deleted_on DATETIME)',
            );
            db.execute(
              'CREATE TABLE hosts(id INTEGER NOT NULL PRIMARY KEY, name TEXT NOT NULL, address TEXT NOT NULL, port INTEGER NOT NULL, username TEXT NOT NULL, credential_id INTEGER NOT NULL REFERENCES credentials(id), tag_id INTEGER NOT NULL REFERENCES tags(id), deleted_on DATETIME)',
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
