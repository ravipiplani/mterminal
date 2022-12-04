import 'package:sqflite/sqflite.dart';
import 'package:terminal/utilities/db.dart';

import '../models/tag.dart';

class TagService {
  final _database = DB.instance;
  final _table = 'tags';

  Future<List<Tag>> get({bool includeDeleted = false}) async {
    final tags = await _database.query(_table, where: 'deleted_on is ?', whereArgs: [null]);
    return tags.map((e) => Tag.fromJson(e)).toList();
  }

  Future<Tag> getById({required int id}) async {
    final tags = await _database.query(_table, where: 'id = ?', whereArgs: [id]);
    return Tag.fromJson(tags.first);
  }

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
