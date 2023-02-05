import 'package:connect/utilities/db.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../config/keys.dart';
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

  Future<Tag> insert({required Map<String, dynamic> details}) async {
    final tagId = await _database.insert(
      _table,
      details,
      conflictAlgorithm: ConflictAlgorithm.fail,
    );
    final tags = await _database.query(_table, where: 'id = ?', whereArgs: [tagId]);
    return Tag.fromJson(tags.first);
  }

  Future<void> update({required int id, required Map<String, dynamic> details}) async {
    await _database.update(_table, details, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> delete({required int id}) async {
    const uuid = Uuid();
    await _database.update(_table, {Keys.name: uuid.v4(), Keys.deletedOn: DateFormat('y-MM-dd HH:mm:ss').format(DateTime.now())},
        where: 'id = ?', whereArgs: [id]);
  }
}
