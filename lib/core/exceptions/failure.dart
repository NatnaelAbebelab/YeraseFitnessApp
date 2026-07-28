class Failure implements Exception {
  final String reason;

  Failure(this.reason);

  factory Failure.userMessage(String message) => Failure(message);
}
