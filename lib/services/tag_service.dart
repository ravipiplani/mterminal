import 'package:sqflite/sqflite.dart';
import 'package:terminal/utilities/db.dart';

import '../models/tag.dart';

class TagService {
  final _database = DB.instance;

  Future<void> insertTag(Tag tag) async {
    final tagMap = tag.toJson();
    tagMap.remove('id');
    await _database.insert(
      'tags',
      tagMap,
      conflictAlgorithm: ConflictAlgorithm.fail,
    );
  }
}
