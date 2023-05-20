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
    } on DioError catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<bool> logIn({required String email, required String password}) async {
    try {
      final response = await _client.post(Endpoint.authLogIn, data: {Keys.email: email, Keys.password: password});
      final data = response.data as Map<String, dynamic>;
      await Preferences.setString(Keys.token, data[Keys.access]);
      await me();
      return true;
    } on DioError catch (e) {
      if (e.response != null && e.response!.statusCode == 401) {
        throw ApiException('Invalid email or password.');
      }
      throw ApiException(e.message);
    }
  }

  Future<Map<String, dynamic>> getUser({required String email}) async {
    try {
      final response = await _client.post(Endpoint.authGetUser, data: {Keys.email: email});
      return response.data;
    } on DioError catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<Map<String, dynamic>> authenticate({required String email, required String A}) async {
    try {
      final response = await _client.post(Endpoint.authAuthenticate, data: {Keys.email: email, Keys.A: A});
      return response.data;
    } on DioError catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<Map<String, dynamic>> verify({required String email, required String A, required String M}) async {
    try {
      final response = await _client.post(Endpoint.authVerify, data: {Keys.email: email, Keys.A: A, Keys.M: M});
      return response.data;
    } on DioError catch (e) {
      throw ApiException(e.message);
    }
  }

  Future<User> me() async {
    try {
      final response = await _client.get(Endpoint.me);
      final data = response.data as Map<String, dynamic>;
      await Preferences.setString(Keys.user, jsonEncode(data));
      return User.fromJson(data);
    } on DioError catch (e) {
      throw ApiException(e.message);
    }
  }
}
