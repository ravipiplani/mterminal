import 'package:json_annotation/json_annotation.dart';

part 'release_info.g.dart';

@JsonSerializable()
class ReleaseInfo {
  ReleaseInfo({required this.version, required this.number, required this.date, required this.notes});

  factory ReleaseInfo.fromJson(Map<String, dynamic> json) => _$ReleaseInfoFromJson(json);

  final String version;
  final String number;
  final DateTime date;
  final String notes;

  Map<String, dynamic> toJson() => _$ReleaseInfoToJson(this);

  @override
  String toString() {
    return 'ReleaseInfo{version: $version, number: $number, date: $date, notes: $notes}';
  }
}
