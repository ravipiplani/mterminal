import 'package:connect/models/tag.dart';
import 'package:json_annotation/json_annotation.dart';

import '../config/keys.dart';
import 'credential.dart';

part 'host.g.dart';

@JsonSerializable()
class Host {
  Host(
      {required this.address,
      required this.port,
      required this.username,
      required this.credential,
      required this.id,
      required this.name,
      required this.tag,
      this.deletedOn});

  factory Host.fromJson(Map<String, dynamic> json) => _$HostFromJson(json);

  final int id;
  final String name;
  final String address;
  final int port;
  final String username;
  final Credential credential;
  final Tag tag;
  @JsonKey(name: Keys.deletedOn)
  final DateTime? deletedOn;

  Map<String, dynamic> toJson() => _$HostToJson(this);

  Host copyWith({String? name}) {
    return Host(id: id, name: name ?? this.name, address: address, port: port, username: username, credential: credential, tag: tag, deletedOn: deletedOn);
  }

  @override
  String toString() {
    return 'Host{id: $id, name: $name, address: $address, port: $port, username: $username, credential: $credential, tag: $tag, deletedOn: $deletedOn}';
  }
}
