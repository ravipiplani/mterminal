import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../config/endpoint.dart';
import '../config/keys.dart';
import '../models/api_exception.dart';
import '../models/user.dart';
import '../utilities/preferences.dart';
import 'api_client.dart';

class AuthenticationService {
  static final _client = ApiClient().init(baseUrl: Endpoint.baseUrl);

  Future<bool> signUp({required String email, required String password}) async {
    try {
      await _client.post(Endpoint.authSignUp, data: {Keys.email: email, Keys.password: password});
      return true;
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<bool> logIn({required String email, required String password}) async {
    try {
      final response = await _client.post(Endpoint.authLogIn, data: {Keys.email: email, Keys.password: password});
      final data = response.data as Map<String, dynamic>;
      await Preferences.setString(Keys.accessToken, data[Keys.access]);
      await Preferences.setString(Keys.refreshToken, data[Keys.refresh]);
      await me();
      return true;
    } on DioException catch (e) {
      if (e.response != null && e.response!.statusCode == 401) {
        throw ApiException('Invalid email or password.');
      }
      throw ApiException(e.message);
    }
  }

  Future<User> me() async {
    try {
      final response = await _client.get(Endpoint.me);
      final data = response.data as Map<String, dynamic>;
      await Preferences.setString(Keys.user, jsonEncode(data));
      return User.fromJson(data);
    } on DioException catch (e) {
      throw ApiException(e.message);
    }
  }
}
