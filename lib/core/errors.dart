class Failure implements Exception {
  final String message;

  Failure([this.message = 'An unexpected error occurred.']);

  @override
  String toString() {
    return 'Failure: $message';
  }
}

// Example custom exceptions for specific error types
class NetworkException extends Failure {
  NetworkException([String message = 'Network request failed.']) : super(message);
}

class NotFoundException extends Failure {
  NotFoundException([String message = 'Resource not found.']) : super(message);
}