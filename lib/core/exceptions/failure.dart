class Failure implements Exception {
  final String reason;

  Failure(this.reason);

  static String userMessage(String rawError) {
    final e = rawError.toLowerCase();
    if (e.contains('socketexception') || e.contains('connection refused') ||
        e.contains('connection reset') || e.contains('no route to host') ||
        e.contains('network is unreachable')) {
      return 'Unable to connect to server. Please check your internet connection.';
    }
    if (e.contains('timeoutexception') || e.contains('timed out') ||
        e.contains('timeout')) {
      return 'Request timed out. Please try again.';
    }
    if (e.contains('formatexception') || e.contains('serialization error')) {
      return 'Something went wrong while processing data. Please try again.';
    }
    if (e.contains('httpexception')) {
      return 'Server communication error. Please try again.';
    }
    return rawError;
  }
}
