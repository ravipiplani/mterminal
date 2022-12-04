import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import 'package:terminal/services/tag_service.dart';
import 'package:uuid/uuid.dart';

import '../config/keys.dart';
import '../models/host.dart';
import '../utilities/db.dart';
import 'credential_service.dart';

class HostService {
  final _database = DB.instance;
  final _table = 'hosts';
  final _credentialService = CredentialService();
  final _tagService = TagService();

  Future<List<Host>> get({bool includeDeleted = false}) async {
    final hosts = await _database.query(_table, where: 'deleted_on is ?', whereArgs: [null]);
    return (await _enrichHosts(hosts)).map((e) => Host.fromJson(e)).toList();
  }

  Future<Host> insert({required Map<String, dynamic> details}) async {
    final hostId = await _database.insert(
      _table,
      details,
      conflictAlgorithm: ConflictAlgorithm.fail,
    );
    final hosts = await _database.query(_table, where: 'id = ?', whereArgs: [hostId]);
    return Host.fromJson((await _enrichHosts(hosts)).first);
  }

  Future<void> update({required int id, required Map<String, dynamic> details}) async {
    await _database.update(_table, details, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> delete({required int id}) async {
    const uuid = Uuid();
    await _database.update(_table, {Keys.name: uuid.v4(), Keys.deletedOn: DateFormat('y-MM-dd HH:mm:ss').format(DateTime.now())},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> _enrichHosts(List<Map<String, dynamic>> hosts) async {
    final enrichedHosts = <Map<String, dynamic>>[];
    for (final host in hosts) {
      final tempHost = Map<String, dynamic>.from(host);

      final credential = await _credentialService.getById(id: int.parse(host['credential_id'].toString()));
      tempHost['credential'] = credential.toJson();
      tempHost.remove('credential_id');

      final tag = await _tagService.getById(id: int.parse(host['tag_id'].toString()));
      tempHost['tag'] = tag.toJson();
      tempHost.remove('tag_id');

      enrichedHosts.add(tempHost);
    }
    return enrichedHosts;
  }
}
