import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/tag.dart';

class TagService {
  Future<void> insertTag(Tag tag) async {
    var databaseFactory = databaseFactoryFfi;
    final database = await databaseFactory.openDatabase(join(await getDatabasesPath(), 'melon_connect.db'));
    final tagMap = tag.toJson();
    tagMap.remove('id');
    await database.insert(
      'tags',
      tagMap,
      conflictAlgorithm: ConflictAlgorithm.fail,
    );
  }
}