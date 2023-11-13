import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../config/endpoint.dart';
import '../config/keys.dart';
import '../models/exceptions/api_exception.dart';
import '../models/team.dart';
import '../models/user.dart';
import '../utilities/preferences.dart';
import 'api_client.dart';

class TeamService {
  static final _client = ApiClient().init(baseUrl: Endpoint.baseUrl);

  Future<Team> getById({required int id}) async {
    try {
      final response = await _client.get(Endpoint.team.replaceAll(':id', id.toString()));
      final teamData = response.data as Map<String, dynamic>;
      return Team.fromJson(teamData);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<Team> update({required int id, required Map<String, dynamic> data}) async {
    try {
      final response = await _client.patch(Endpoint.team.replaceAll(':id', id.toString()), data: data);
      final teamData = response.data as Map<String, dynamic>;
      return Team.fromJson(teamData);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }
}
