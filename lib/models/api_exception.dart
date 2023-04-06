class ApiException implements Exception {
  final String message;

  ApiException(String? message) : message = message ?? 'Something went wrong!';

  @override
  String toString() {
    return message;
  }
}
