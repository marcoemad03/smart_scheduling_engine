class AppException implements Exception {
  final String message;
  final String? code;

  AppException(this.message, {this.code});

  @override
  String toString() => 'AppException: $message';
}

class NetworkException extends AppException {
  NetworkException(super.message) : super(code: 'network_error');
}

class ValidationException extends AppException {
  final Map<String, List<String>> errors;

  ValidationException(super.message, this.errors)
      : super(code: 'validation_error');
}

class AuthException extends AppException {
  AuthException(super.message) : super(code: 'auth_error');
}

class PermissionException extends AppException {
  PermissionException(super.message)
      : super(code: 'permission_denied');
}
