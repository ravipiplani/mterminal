import 'package:connect/utilities/preferences.dart';
import 'package:dio/dio.dart';

import '../config/keys.dart';

class ApiClient {
  Dio init({required String baseUrl}) {
    final dio = Dio();
    dio.options.baseUrl = baseUrl;
    final interceptors = [AppInterceptor(), LogInterceptor(requestBody: true, responseBody: true)];
    dio.interceptors.addAll(interceptors);
    dio.options.receiveTimeout = const Duration(seconds: 30);
    return dio;
  }
}

class AppInterceptor extends QueuedInterceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    try {
      //Auth Token
      if (Preferences.getString(Keys.token).isNotEmpty) {
        options.headers.addAll({'Authorization': 'Bearer ${Preferences.getString(Keys.token)}'});
      }
    } catch (_) {}
    handler.next(options);
  }

  @override
  void onError(DioError err, ErrorInterceptorHandler handler) {
    if (err.response != null && err.response!.statusCode == 403) {
      try {
        Preferences.remove(Keys.token);
      } on Exception {
        // do nothing
      }
    }
    handler.next(err);
  }
}
