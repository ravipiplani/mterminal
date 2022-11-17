import 'package:json_annotation/json_annotation.dart';
import 'package:terminal/models/identity.dart';
import 'package:terminal/models/tag.dart';

part 'host.g.dart';

@JsonSerializable()
class Host {
  Host({required this.address, required this.port, required this.username, required this.identity, required this.id, required this.name, required this.tags});

  factory Host.fromJson(Map<String, dynamic> json) => _$HostFromJson(json);

  final int id;
  final String name;
  final String address;
  final int port;
  final String username;
  final Identity identity;
  final List<Tag> tags;

  Map<String, dynamic> toJson() => _$HostToJson(this);

  @override
  String toString() {
    return 'Host{id: $id, name: $name, address: $address, port: $port, username: $username, identity: $identity, tags: $tags}';
  }
}
