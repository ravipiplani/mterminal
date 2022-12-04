import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import 'package:terminal/config/keys.dart';
import 'package:terminal/utilities/db.dart';
import 'package:uuid/uuid.dart';

import '../models/credential.dart';

class CredentialService {
  final _database = DB.instance;
  final _table = 'credentials';

  Future<List<Credential>> get({bool includeDeleted = false}) async {
    final credentials = await _database.query(_table, where: 'deleted_on is ?', whereArgs: [null]);
    return credentials.map((e) => Credential.fromJson(e)).toList();
  }

  Future<Credential> getById({required int id}) async {
    final credentials = await _database.query(_table, where: 'id = ?', whereArgs: [id]);
    return Credential.fromJson(credentials.first);
  }

  Future<Credential> insert({required Map<String, dynamic> details}) async {
    final credentialId = await _database.insert(
      _table,
      details,
      conflictAlgorithm: ConflictAlgorithm.fail,
    );
    final credentials = await _database.query(_table, where: 'id = ?', whereArgs: [credentialId]);
    return Credential.fromJson(credentials.first);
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
