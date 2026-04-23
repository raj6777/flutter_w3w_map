/// Custom exceptions for What3Words operations.
class W3WException implements Exception {
  final String message;
  final String? code;

  W3WException(this.message, {this.code});

  @override
  String toString() => 'W3WException: $message ${code != null ? '($code)' : ''}';
}

/// Exception thrown when the API request times out.
class W3WTimeoutException extends W3WException {
  W3WTimeoutException() : super('The request to What3Words API timed out.');
}

/// Exception thrown when the API returns an error.
class W3WApiException extends W3WException {
  W3WApiException(String message, String code) : super(message, code: code);
}

/// Exception thrown when there is a network-level error.
class W3WNetworkException extends W3WException {
  W3WNetworkException(String message) : super(message);
}
