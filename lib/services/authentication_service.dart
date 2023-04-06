import 'dart:async';

import 'package:connect/utilities/preferences.dart';
import 'package:dio/dio.dart';

import '../config/endpoint.dart';
import '../config/keys.dart';
import '../models/api_exception.dart';
import 'api_client.dart';

class AuthenticationService {
  static final _client = ApiClient().init(baseUrl: Endpoint.baseUrl);

  Future<bool> signUp({required String email, required String password}) async {
    try {
      await _client.post(Endpoint.authSignUp, data: {Keys.email: email, Keys.password: password});
      return true;
    } on DioError catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<bool> logIn({required String email, required String password}) async {
    try {
      final response = await _client.post(Endpoint.authLogIn, data: {Keys.email: email, Keys.password: password});
      final data = response.data as Map<String, dynamic>;
      await Preferences.setString(Keys.token, data[Keys.access]);
      return true;
    } on DioError catch (e) {
      if (e.response != null && e.response!.statusCode == 401) {
        throw ApiException('Invalid email or password.');
      }
      throw ApiException(e.message);
    }
  }
}
